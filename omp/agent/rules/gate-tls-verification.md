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

This disables TLS verification, which turns the connection into one anyone on the path can read or alter. For a self-signed or private CA, trust that CA instead (`--cacert`, `SSL_CERT_FILE`, `NODE_EXTRA_CA_CERTS`, or the client's `ca` option). Disable verification only when the user asked for it for a local throwaway target, and scope it to that one call.
