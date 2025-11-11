package keycloak

import (
	"context"

	"github.com/pkg/errors"
)

func (i *keyCloakIAM) Refresh(ctx context.Context, refreshToken string) (string, error) {
	refreshed, err := i.kc.RefreshToken(
		ctx,
		refreshToken,
		i.kc.ClientID,
		i.kc.ClientSecret,
		i.kc.Realm,
	)
	if err != nil {
		return "", errors.Wrap(err, "keycloak")
	}
	return packToken(refreshed)
}
