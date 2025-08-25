package config

type Config struct {
	ListenAddr string `json:"addr"`
	ListenPort int    `json:"port"`
}
