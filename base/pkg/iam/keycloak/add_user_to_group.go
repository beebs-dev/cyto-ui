package keycloak

import (
	"context"

	"github.com/pkg/errors"
)

func (i *keyCloakIAM) AddUserToGroup(
	ctx context.Context,
	userID string,
	groupID string,
) error {
	accessToken, err := i.refreshAccessToken(ctx)
	if err != nil {
		return err
	}
	if err := i.kc.AddUserToGroup(
		ctx,
		accessToken,
		i.kc.Realm,
		userID,
		groupID,
	); err != nil {
		return errors.Wrap(err, "keycloak")
	}
	return nil
}
