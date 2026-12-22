# WJ

[English](README.md) · [配置示例](conf/) · [版本发布](https://github.com/hustwujing/wj/releases)

WJ 是 [hustwujing](https://github.com/hustwujing) 维护的反向代理项目。客户端 `wjc` 连接服务端 `wjs`，支持 TCP、UDP、HTTP、HTTPS 与点对点连接。项目来源及许可见 [NOTICE](NOTICE) 和 [LICENSE](LICENSE)。

## 构建与验证

使用 Go 1.26 和 Node.js 22，在项目根目录执行以下命令。

```sh
make web-ci
make build
bin/wjs verify -c conf/wjs.toml
bin/wjc verify -c conf/wjc.toml
```

只需要命令行程序时，干净检出后直接运行 `make build`。默认示例用于本机验证，公网部署前请设置身份认证并限制访问来源。

## 运行

在服务端执行 `bin/wjs -c conf/wjs.toml`，在客户端执行 `bin/wjc -c conf/wjc.toml`。
跨机器运行时，将客户端配置的 `serverAddr` 设为服务端地址，并核对两端端口和认证设置。

- [客户端完整示例](conf/wjc_full_example.toml)
- [服务端完整示例](conf/wjs_full_example.toml)
- [运维文件](ops/)
- [迁移说明](doc/migration.md)
