# Makefile for spire-kms project

# 1. 读取工具版本信息
include .tool_version

# 2. 定义目录和路径变量
TOOL_CHAIN_DIR := .toolchain
PROTO_DIR := proto/v1

# 工具目录
GO_DIR := $(TOOL_CHAIN_DIR)/go/$(GO_VERSION)
PROTOC_DIR := $(TOOL_CHAIN_DIR)/protoc/$(PROTOC_VERSION)
PROTOC_GEN_GO_DIR := $(TOOL_CHAIN_DIR)/protoc-gen-go/$(PROTOC_GEN_GO_VERSION)
PROTOC_GEN_GO_GRPC_DIR := $(TOOL_CHAIN_DIR)/protoc-gen-go-grpc/$(PROTOC_GEN_GO_GRPC_VERSION)

# 工具二进制路径
GO_BIN := $(GO_DIR)/bin/go
PROTOC_BIN := $(PROTOC_DIR)/bin/protoc
PROTOC_GEN_GO_BIN := $(PROTOC_GEN_GO_DIR)/protoc-gen-go
PROTOC_GEN_GO_GRPC_BIN := $(PROTOC_GEN_GO_GRPC_DIR)/protoc-gen-go-grpc

# 工具下载URL
OS := $(shell uname -s | tr '[:upper:]' '[:lower:]')
ARCH := $(shell uname -m)
ifeq ($(ARCH),x86_64)
    ARCH := amd64
else ifeq ($(ARCH),aarch64)
    ARCH := arm64
endif

GO_URL := https://dl.google.com/go/go$(GO_VERSION).$(OS)-$(ARCH).tar.gz
PROTOC_OS := $(OS)
ifeq ($(OS),darwin)
    PROTOC_OS := osx
endif
PROTOC_URL := https://github.com/protocolbuffers/protobuf/releases/download/v$(PROTOC_VERSION)/protoc-$(PROTOC_VERSION)-$(PROTOC_OS)-$(ARCH).zip

# 环境变量
GO_PATH := PATH="$(GO_DIR)/bin:$(PATH)"
PROTOC_PATH := PATH="$(PROTOC_DIR)/bin:$(PROTOC_GEN_GO_DIR):$(PROTOC_GEN_GO_GRPC_DIR):$(PATH)"

# 3. 默认目标
.DEFAULT_GOAL := generate

# 4. 主要目标定义
.PHONY: generate toolchain-check toolchain-install clean help

# 生成代码
generate: toolchain-check
	@echo "生成protobuf和gRPC代码..."
	@$(PROTOC_PATH) $(PROTOC_BIN) --go_out=. --go_opt=paths=source_relative \
	         --go-grpc_out=. --go-grpc_opt=paths=source_relative \
	         --plugin=protoc-gen-go=$(PROTOC_GEN_GO_BIN) \
	         --plugin=protoc-gen-go-grpc=$(PROTOC_GEN_GO_GRPC_BIN) \
	         $(PROTO_DIR)/kms.proto
	@echo "代码生成成功!"

# 检查工具链版本
toolchain-check: check-go check-protoc check-protoc-gen-go check-protoc-gen-go-grpc
	@echo "所有工具链版本检查完成!"

# 安装所有工具链
toolchain-install: install-go install-protoc install-protoc-gen-go install-protoc-gen-go-grpc
	@echo "所有工具链安装完成!"

# 清理工具链和生成的文件
clean:
	@echo "清理生成的代码和工具链..."
	@rm -rf $(TOOL_CHAIN_DIR)
	@rm -f $(PROTO_DIR)/*.pb.go
	@echo "清理完成!"

# 显示帮助信息
help:
	@echo "使用方法: make <目标>"
	@echo "可用目标:"
	@echo "  generate         - 生成protobuf和gRPC代码 (默认)"
	@echo "  toolchain-check - 检查工具链版本，安装不一致的工具"
	@echo "  toolchain-install - 安装所有工具链到.toolchain目录"
	@echo "  clean            - 清理工具链和生成的代码"
	@echo "  help             - 显示此帮助信息"

# 5. 工具检查和安装目标

# Go工具检查
check-go:
	@echo "检查Go版本..."
	@if command -v go &> /dev/null; then \
	  current_go_version=$$(go version | cut -d' ' -f3 | sed 's/go//'); \
	  if [ "$$current_go_version" = "$(GO_VERSION)" ]; then \
	    echo "系统Go版本 $$current_go_version 与要求版本 $(GO_VERSION) 匹配。"; \
	    if [ ! -e $(GO_BIN) ]; then \
	      echo "创建Go符号链接..."; \
	      mkdir -p $(GO_DIR)/bin; \
	      ln -s $$(which go) $(GO_BIN); \
	    fi \
	  else \
	    echo "系统Go版本 $$current_go_version 与要求版本 $(GO_VERSION) 不匹配。将安装要求版本。"; \
	    $(MAKE) install-go; \
	  fi \
	else \
	  echo "未找到Go。将安装要求版本 $(GO_VERSION)。"; \
	  $(MAKE) install-go; \
	fi

# Go工具安装
install-go:
	@echo "安装Go $(GO_VERSION)..."
	@rm -rf $(GO_DIR)
	@mkdir -p $(GO_DIR)
	@curl -sSfL $(GO_URL) | tar xz -C $(GO_DIR) --strip-components=1
	@echo "Go安装完成!"

# Protoc工具检查
check-protoc:
	@echo "检查protoc版本..."
	@if command -v protoc &> /dev/null; then \
	  current_protoc_version=$$(protoc --version | cut -d' ' -f2); \
	  if [ "$$current_protoc_version" = "$(PROTOC_VERSION)" ]; then \
	    echo "系统protoc版本 $$current_protoc_version 与要求版本 $(PROTOC_VERSION) 匹配。"; \
	    if [ ! -e $(PROTOC_BIN) ]; then \
	      echo "创建protoc符号链接..."; \
	      mkdir -p $(PROTOC_DIR)/bin; \
	      ln -s $$(which protoc) $(PROTOC_BIN); \
	    fi \
	  else \
	    echo "系统protoc版本 $$current_protoc_version 与要求版本 $(PROTOC_VERSION) 不匹配。将安装要求版本。"; \
	    $(MAKE) install-protoc; \
	  fi \
	else \
	  echo "未找到protoc。将安装要求版本 $(PROTOC_VERSION)。"; \
	  $(MAKE) install-protoc; \
	fi

# Protoc工具安装
install-protoc:
	@echo "安装protoc $(PROTOC_VERSION)..."
	@rm -rf $(PROTOC_DIR)
	@mkdir -p $(PROTOC_DIR)
	@curl -sSfL $(PROTOC_URL) -o $(TOOL_CHAIN_DIR)/protoc.zip
	@unzip -q -d $(PROTOC_DIR) $(TOOL_CHAIN_DIR)/protoc.zip
	@rm $(TOOL_CHAIN_DIR)/protoc.zip
	@echo "protoc安装完成!"

# Protoc-gen-go工具检查
check-protoc-gen-go:
	@echo "检查protoc-gen-go版本..."
	@if command -v protoc-gen-go &> /dev/null; then \
	  current_version=$$(protoc-gen-go --version | cut -d' ' -f2); \
	  if [ "$$current_version" = "$(PROTOC_GEN_GO_VERSION)" ]; then \
	    echo "系统protoc-gen-go版本 $$current_version 与要求版本 $(PROTOC_GEN_GO_VERSION) 匹配。"; \
	    if [ ! -e $(PROTOC_GEN_GO_BIN) ]; then \
	      echo "创建protoc-gen-go符号链接..."; \
	      mkdir -p $(PROTOC_GEN_GO_DIR); \
	      ln -s $$(which protoc-gen-go) $(PROTOC_GEN_GO_BIN); \
	    fi \
	  else \
	    echo "系统protoc-gen-go版本 $$current_version 与要求版本 $(PROTOC_GEN_GO_VERSION) 不匹配。将安装要求版本。"; \
	    $(MAKE) install-protoc-gen-go; \
	  fi \
	else \
	  echo "未找到protoc-gen-go。将安装要求版本 $(PROTOC_GEN_GO_VERSION)。"; \
	  $(MAKE) install-protoc-gen-go; \
	fi

# Protoc-gen-go工具安装
install-protoc-gen-go: $(GO_BIN)
	@echo "安装protoc-gen-go $(PROTOC_GEN_GO_VERSION)..."
	@rm -rf $(PROTOC_GEN_GO_DIR)
	@mkdir -p $(PROTOC_GEN_GO_DIR)
	@$(GO_PATH) go install google.golang.org/protobuf/cmd/protoc-gen-go@v$(PROTOC_GEN_GO_VERSION)
	@cp $(shell $(GO_PATH) go env GOPATH)/bin/protoc-gen-go $(PROTOC_GEN_GO_BIN)
	@echo "protoc-gen-go安装完成!"

# Protoc-gen-go-grpc工具检查
check-protoc-gen-go-grpc:
	@echo "检查protoc-gen-go-grpc版本..."
	@if command -v protoc-gen-go-grpc &> /dev/null; then \
	  current_version=$$(protoc-gen-go-grpc --version | cut -d' ' -f2); \
	  if [ "$$current_version" = "$(PROTOC_GEN_GO_GRPC_VERSION)" ]; then \
	    echo "系统protoc-gen-go-grpc版本 $$current_version 与要求版本 $(PROTOC_GEN_GO_GRPC_VERSION) 匹配。"; \
	    if [ ! -e $(PROTOC_GEN_GO_GRPC_BIN) ]; then \
	      echo "创建protoc-gen-go-grpc符号链接..."; \
	      mkdir -p $(PROTOC_GEN_GO_GRPC_DIR); \
	      ln -s $$(which protoc-gen-go-grpc) $(PROTOC_GEN_GO_GRPC_BIN); \
	    fi \
	  else \
	    echo "系统protoc-gen-go-grpc版本 $$current_version 与要求版本 $(PROTOC_GEN_GO_GRPC_VERSION) 不匹配。将安装要求版本。"; \
	    $(MAKE) install-protoc-gen-go-grpc; \
	  fi \
	else \
	  echo "未找到protoc-gen-go-grpc。将安装要求版本 $(PROTOC_GEN_GO_GRPC_VERSION)。"; \
	  $(MAKE) install-protoc-gen-go-grpc; \
	fi

# Protoc-gen-go-grpc工具安装
install-protoc-gen-go-grpc: $(GO_BIN)
	@echo "安装protoc-gen-go-grpc $(PROTOC_GEN_GO_GRPC_VERSION)..."
	@rm -rf $(PROTOC_GEN_GO_GRPC_DIR)
	@mkdir -p $(PROTOC_GEN_GO_GRPC_DIR)
	@$(GO_PATH) go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v$(PROTOC_GEN_GO_GRPC_VERSION)
	@cp $(shell $(GO_PATH) go env GOPATH)/bin/protoc-gen-go-grpc $(PROTOC_GEN_GO_GRPC_BIN)
	@echo "protoc-gen-go-grpc安装完成!"
