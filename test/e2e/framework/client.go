package framework

import (
	clientsdk "github.com/hustwujing/wj/pkg/sdk/client"
)

func (f *Framework) APIClientForWjc(port int) *clientsdk.Client {
	return clientsdk.New("127.0.0.1", port)
}
