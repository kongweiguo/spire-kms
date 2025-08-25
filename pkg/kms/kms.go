package kms

import (
	"context"

	spirekmsv1 "github.com/kongweiguo/spire-kms/proto/v1"
	codes "google.golang.org/grpc/codes"
	status "google.golang.org/grpc/status"
)

func NewKeyManagementServiceServer() *KeyManagementServiceServer {
	return &KeyManagementServiceServer{}
}

type KeyManagementServiceServer struct{}

func (KeyManagementServiceServer) CreateTrustDomain(context.Context, *spirekmsv1.CreateTrustDomainRequest) (*spirekmsv1.CreateTrustDomainResponse, error) {
	return nil, status.Errorf(codes.Unimplemented, "method CreateTrustDomain not implemented")
}
func (KeyManagementServiceServer) GetKeyPair(context.Context, *spirekmsv1.GetKeyPairRequest) (*spirekmsv1.GetKeyPairResponse, error) {
	return nil, status.Errorf(codes.Unimplemented, "method GetKeyPair not implemented")
}
func (KeyManagementServiceServer) GetPublicKeys(context.Context, *spirekmsv1.GetPublicKeysRequest) (*spirekmsv1.GetPublicKeysResponse, error) {
	return nil, status.Errorf(codes.Unimplemented, "method GetPublicKeys not implemented")
}
func (KeyManagementServiceServer) SignData(context.Context, *spirekmsv1.SignDataRequest) (*spirekmsv1.SignDataResponse, error) {
	return nil, status.Errorf(codes.Unimplemented, "method SignData not implemented")
}
