package keycloak

import (
	"context"

	"github.com/Nerzal/gocloak/v13"
	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
)

func (i *keyCloakIAM) CreateGroup(ctx context.Context, name string) (*iam.Group, error) {
	accessToken, err := i.refreshAccessToken(ctx)
	if err != nil {
		return nil, err
	}
	groupID, err := i.kc.CreateGroup(
		ctx,
		accessToken,
		i.kc.Realm,
		gocloak.Group{
			Name: gocloak.StringP(name),
		},
	)
	if err != nil {
		return nil, errors.Wrap(err, "keycloak")
	}
	return &iam.Group{
		ID:   groupID,
		Name: name,
	}, nil
}
