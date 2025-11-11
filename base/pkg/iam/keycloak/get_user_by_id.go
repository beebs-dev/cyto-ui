package keycloak

import (
	"context"

	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
)

func (i *keyCloakIAM) GetUserByID(
	ctx context.Context,
	id string,
) (*iam.User, error) {
	accessToken, err := i.refreshAccessToken(ctx)
	if err != nil {
		return nil, err
	}
	user, err := i.kc.GetUserByID(
		ctx,
		accessToken,
		i.kc.Realm,
		id,
	)
	if err != nil {
		return nil, errors.Wrap(err, "keycloak")
	}
	return convertUser(user), nil
}
