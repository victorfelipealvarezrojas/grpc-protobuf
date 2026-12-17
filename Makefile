GO_MODULE := github.com/victorfelipealvarezrojas/grpc-protobuf

.PHONY: clean
clean:
ifeq ($(OS), Windows_NT)
	if exist "grpc-proto\protogen" rd /s /q grpc-proto\protogen
	mkdir grpc-proto\protogen\go
else
	rm -fR ./grpc-proto/protogen
	mkdir -p ./grpc-proto/protogen/go
endif


.PHONY: protoc-go
protoc-go:
	protoc --proto_path=grpc-proto \
	--go_opt=module=${GO_MODULE} --go_out=. \
	--go-grpc_opt=module=${GO_MODULE} --go-grpc_out=. \
	./grpc-proto/proto/hello/*.proto \
	./grpc-proto/proto/payment/*.proto \
	./grpc-proto/proto/transaction/*.proto

.PHONY: build
build: clean protoc-go


.PHONY: pipeline-init
pipeline-init:
	sudo apt-get install -y protobuf-compiler golang-goprotobuf-dev
	go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
	go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest


.PHONY: pipeline-build
pipeline-build: pipeline-init build
