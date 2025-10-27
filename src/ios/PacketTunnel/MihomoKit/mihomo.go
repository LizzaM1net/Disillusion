package mihomoKit

import (
	"encoding/base64"
	"path/filepath"
	"strings"
	"time"

	"github.com/eycorsican/go-tun2socks/core"
	"github.com/eycorsican/go-tun2socks/proxy/socks"
	"github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/common/convert"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/log"
	T "github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mihomo/tunnel/statistic"
	"gopkg.in/yaml.v3"
)

var (
	stack           core.LWIPStack
	trafficReceiver TrafficReceiver
	logger          RealTimeLogger
)

type PacketFlow interface {
	WritePacket(packet []byte)
}

type TrafficReceiver interface {
	ReceiveTraffic(up int64, down int64)
}

type RealTimeLogger interface {
	Log(level int, payload string)
}

func Init() {
	// Just empty function to load go runtime
}

func ReadPacket(data []byte) {
	stack.Write(data)
}

func Setup(flow PacketFlow, homeDir string, config string) error {
	go fetchLogs()
	constant.SetHomeDir(homeDir)
	constant.SetConfig("")
	cfg, err := executor.ParseWithBytes(([]byte)(config))
	if err != nil {
		return err
	}
	executor.ApplyConfig(cfg, true)
	stack = core.NewLWIPStack()
	core.RegisterTCPConnHandler(socks.NewTCPHandler("127.0.0.1", uint16(cfg.General.MixedPort)))
	core.RegisterUDPConnHandler(socks.NewUDPHandler("127.0.0.1", uint16(cfg.General.MixedPort), 30*time.Second))
	core.RegisterOutputFn(func(data []byte) (int, error) {
		flow.WritePacket(data)
		return len(data), nil
	})
	go fetchTraffic()
	return nil
}

func ApplyConfig(uuid string) error {
	if stack == nil {
		return nil
	}
	path := filepath.Join(constant.Path.HomeDir(), uuid, "config.yaml")
	cfg, err := executor.ParseWithPath(path)
	if err != nil {
		return err
	}
	constant.SetConfig(path)
	CloseAllConnections()
	cfg.General = executor.GetGeneral()
	executor.ApplyConfig(cfg, false)
	return nil
}

func SetTunnelMode(mode string) {
	if stack == nil {
		return
	}
	CloseAllConnections()
	T.SetMode(T.ModeMapping[mode])
}

func CloseAllConnections() {
	statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
		c.Close()
		return true
	})
}

func SetTrafficReceiver(receive TrafficReceiver) {
	trafficReceiver = receive
}

func fetchTraffic() {
	tick := time.NewTicker(time.Second)
	defer tick.Stop()
	t := statistic.DefaultManager
	for range tick.C {
		if trafficReceiver == nil {
			continue
		}
		up, down := t.Now()
		trafficReceiver.ReceiveTraffic(up, down)
	}
}

func SetRealTimeLogger(l RealTimeLogger) {
	logger = l
}

func fetchLogs() {
	sub := log.Subscribe()
	defer log.UnSubscribe(sub)
	for log := range sub {
		if logger == nil {
			continue
		}
		logger.Log(int(log.LogLevel), log.Payload)
	}
}

// Offline functions

type Config interface {
	Name() string
	Config() string
	IsValid() bool
}

type ProxyConfig struct {
	name   string
	config string
}

func (p ProxyConfig) Name() string {
	return p.name
}

func (p ProxyConfig) Config() string {
	return p.config
}

func (p ProxyConfig) IsValid() bool {
	return p.name != "" && p.config != ""
}

func ConvertsV2Ray(link string) Config {
	link = strings.Split(link, "\n")[0]
	link = strings.TrimSpace(link)
	config := base64.StdEncoding.EncodeToString([]byte(link))
	configMap, err := convert.ConvertsV2Ray([]byte(config))
	if err != nil || len(configMap) != 1 {
		return ProxyConfig{"", ""}
	}
	ps := provider.ProxySchema{Proxies: configMap}
	buf, err := yaml.Marshal(ps)
	if err != nil {
		return ProxyConfig{"", ""}
	}
	return ProxyConfig{configMap[0]["name"].(string), string(buf)}
}

// func ConvertsV2Ray(link string) string {
// 	link = strings.Split(link, "\n")[0]
// 	link = strings.TrimSpace(link)
// 	config := base64.StdEncoding.EncodeToString([]byte(link))
// 	configMap, err := convert.ConvertsV2Ray([]byte(config))
// 	if err != nil || len(configMap) != 1 {
// 		return ""
// 	}
// 	return configMap[0]["name"].(string)
// }
