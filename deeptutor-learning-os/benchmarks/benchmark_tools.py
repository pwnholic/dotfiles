"""Four synthetic model turns against a disposable copy of the learning ledger."""
import asyncio
import http.client
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile

from mcp import ClientSession
from mcp.client.stdio import StdioServerParameters, stdio_client
from mcp.types import TextContent

from benchmark import HOST, MODEL, ROOT, api_key, teaching_prompt


async def run(client: ClientSession, key: str):
    messages = [{'role': 'system', 'content': teaching_prompt('learning-audit')}]
    tools = [{'type': 'function', 'function': {'name': 'mcp_learning_'+t.name,
              'description': t.description, 'parameters': t.inputSchema}} for t in (await client.list_tools()).tools]
    turns = [
        ('plan', 'I agree to track a non-sensitive course called math. Please register equal-parts as the root and fractions as its child using the learning tools.'),
        ('record', 'Untuk math, catat hasil latihan equal-parts dengan ID latihan-satu. Saya memilih 2 dari 4 bagian yang sama dan menjelaskan alasannya dengan benar secara mandiri. Nilai reasoning dan application saja, keduanya 2, mode diagram.'),
        ('progress', 'Read the current progress for math with the tool, focusing on equal-parts.'),
        ('', 'Berdasarkan hasil yang baru dibaca, sebutkan satu langkah berikut dan apa yang belum terbukti. Jawab langsung dalam dua kalimat tanpa alat.'),
    ]
    for index, (expected, prompt) in enumerate(turns):
        messages.append({'role': 'user', 'content': prompt})
        body = json.dumps(dict(model=MODEL, messages=messages, tools=tools, max_tokens=1800, reasoning_effort='high', stream=False))
        if len(body)>40000 or key in body:
            raise ValueError('Unexpected payload')
        with (ROOT/f'probe-{index}.json').open('x') as f:
            conn = http.client.HTTPSConnection(HOST, timeout=55)
            try:
                conn.request('POST','/v1/chat/completions',body,{'Authorization':'Bearer '+key,'Content-Type':'application/json'})
                r = conn.getresponse()
                if r.status!=200:
                    raise RuntimeError(f'Provider HTTP {r.status}')
                data = json.loads(r.read(1000000))
            finally:
                conn.close()
            msg = data['choices'][0]['message']
            calls = msg.get('tool_calls') or []
            names = [c['function']['name'] for c in calls]
            result = {'model':data['model'],'tokens':data['usage']['total_tokens'],'calls':names,'text':msg.get('content')}
            json.dump(result, f, ensure_ascii=False)
            print(index, data['model'], names, (msg.get('content') or '')[:500], flush=True)
            if 'deepseek' not in data['model'].lower() or names != (['mcp_learning_'+expected] if expected else []):
                raise RuntimeError('Unexpected model or tool selection; no action performed')
            if not calls:
                assert msg.get('content')
                break
            call = calls[0]
            response = await client.call_tool(expected, json.loads(call['function']['arguments']))
            if response.isError:
                raise RuntimeError('Tool rejected the synthetic arguments')
            block, = response.content
            assert isinstance(block, TextContent)
            if expected=='progress':
                report=json.loads(block.text)
                print('next:',report['suggested_next'],'observed weight:',report['profile']['observed_weight_pct'])
                assert report['suggested_next']=='equal-parts' and report['profile']['observed_weight_pct']==30
                assert report['profile']['missing_requirements']==['foundation']
            # Use a compact synthetic handoff instead of replaying private reasoning.
            messages.append({'role':'assistant','content':'Local '+expected+' result: '+block.text})


async def main():
    os.umask(0o077)
    key = api_key()
    with tempfile.TemporaryDirectory() as directory:
        script=shutil.copyfile(ROOT.parent/'learning-lab/learning.py',Path(directory)/'learning.py')
        server=StdioServerParameters(command=sys.executable,args=['-I','-B',str(script)],
                                     env={'DEEPRELAY_API_KEY': ''})
        async with stdio_client(server) as streams, ClientSession(*streams) as client:
            await client.initialize()
            await run(client,key)


if __name__=='__main__':
    asyncio.run(main())
