---
description: Gate on disabling TLS certificate verification in code, config, or shell commands.
condition:
  - '\bverify\s*=\s*False\b'
  - '\bverify_ssl\s*[:=]\s*(?:false|False)\b'
  - '\brejectUnauthorized\s*:\s*false\b'
  - '\bInsecureSkipVerify\s*:\s*true\b'
  - '\bdanger_accept_invalid_(?:certs|hostnames)\(\s*true\s*\)'
  - '\bNODE_TLS_REJECT_UNAUTHORIZED\s*=\s*[\\"'']*0\b'
  - '\bPYTHONHTTPSVERIFY=0\b'
  - '\bssl\._create_unverified_context\b|\bcheck_hostname\s*=\s*False\b|\bssl\.CERT_NONE\b'
  - '\bcurl\b[^\n;&|]*\s(?:-[a-zA-Z]*k[a-zA-Z]*|--insecure)(?=[\s\\"'']|$)'
  - '\bwget\b[^\n;&|]*--no-check-certificate\b'
  - '\bGIT_SSL_NO_VERIFY\b|\bhttp\.sslVerify(?:\s*=\s*|\s+)false\b'
  - '\bstrict-ssl(?:\s*=\s*|\s+)false\b'
scope: tool
interruptMode: tool-only
repeatMode: always
---

Keep certificate verification enabled. Configure the correct CA through the client's trust settings. Only consider an exception for a local disposable target explicitly authorized by the user, limited to one invocation.
