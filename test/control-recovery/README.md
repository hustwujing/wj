# FRP 入口加固

基于上游 v0.72.0。检出 control-reliability 分支后在仓库根目录执行。使用 Go 1.26.12。

```sh
go test -tags noweb ./pkg/msg ./server ./client
for role in frpc frps; do
  CGO_ENABLED=0 go build -buildvcs=false -trimpath -tags "$role,noweb" -o "$role-new" "./cmd/$role"
done
python3 test/control-recovery/recovery.py
```

控制消息入队、写入及客户端工作连接注册写入各限 8 秒。控制通道阻塞时断开并重连，工作连接注册后清除写期限，业务传输不设此期限。服务端等待工作连接从申请开始计时，控制会话关闭时退出等待。测试仅暂停本机临时服务端，检查心跳超时和转发恢复。

两端关闭 tcpMux，使用 TLS 和独立随机共享令牌，校验登录、心跳和工作连接。客户端每 10 秒发心跳，30 秒未收到响应重连，首次登录失败继续重试，拨号超时 6 秒，预留 3 条工作连接。服务端 40 秒未收到心跳清理会话，等待工作连接 8 秒。双方 TCP 保活间隔设为 10 秒。密钥只放在受限配置文件内。

发布前核对所有客户端、代理和监听端口，两端分别执行 verify -c 配置文件。保留原单元和二进制，用 systemd 覆盖 ExecStart，设置定时回滚。同步重启后验证三个监听端口、页面响应、心跳和重连，再取消回滚。失败时两端同步撤销本次覆盖，daemon-reload 后重启，检查原配置恢复。旧配置缺少令牌，回滚后需尽快恢复认证。

## 版本维护

默认分支 control-reliability 维护自有版本。v0.72.0-updream.1 对应首次部署的源码，原构建自动嵌入了外层仓库的 Git 信息。比较构建时应对两份源码统一使用上面的构建参数。

后续修复在本仓库提交。升级时从 fatedier/frp 选取明确的上游标签，在独立分支合并并检查控制通道、心跳、工作连接和认证的变化。通过单元测试和回环恢复测试后，先提交，再标记 vX.Y.Z-updream.N，记录两端二进制校验值和回滚版本。部署配置、凭据及二进制不进源码库。

v0.72.0-updream.2 bounds login writes to 8 seconds and limits simultaneous
work dials and registrations to 32 per client control session. A saturated
client skips additional dial requests. The server waits for any available
connection within its existing userConnTimeout budget, shared across queueing,
pool retries and startup writes. Entries older than five minutes are retired
when another attempt is available. This is not a liveness guarantee against
silent packet loss. Heartbeat diagnostics measure the interval between replies,
not round-trip time. Existing reconnect jitter is unchanged.
