# WJ migration

WJ is a fork of [frp](https://github.com/fatedier/frp). See [NOTICE](../NOTICE).

| Component | WJ |
| --- | --- |
| Go module | `github.com/hustwujing/wj` |
| Client | `bin/wjc -c /etc/wj/wjc.toml` |
| Server | `bin/wjs -c /etc/wj/wjs.toml` |
| Web workspaces | `web/wjc`, `web/wjs` |
| Service units | `wjc.service`, `wjs.service` |
| Metrics | `wj_server_*` |

Keep your existing proxy names, authentication settings and ports. Copy
each configuration to its new path with restrictive permissions. Update
absolute file paths in the copies and run the corresponding `verify -c`
command before switching one endpoint at a time. Retain previous releases
for rollback. Switch service monitors along with the service they supervise.

The protocol magic, encryption contexts, QUIC negotiation, WebSocket path and
plugin trace header retain upstream values so peers can migrate separately.
The release compatibility tests fetch unmodified baseline archives from
upstream. New environment variables in the build and test scripts use WJ,
WJC and WJS prefixes. Template variables supplied in existing configurations
remain user-defined.
