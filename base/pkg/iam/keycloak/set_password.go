package keycloak

import (
	"context"
	"net/http"

	"github.com/Nerzal/gocloak/v13"
	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
)

func (i *keyCloakIAM) SetPassword(
	ctx context.Context,
	username string,
	password string,
	temporary bool,
) error {
	accessToken, err := i.refreshAccessToken(ctx)
	if err != nil {
		return err
	}
	userID, err := i.resolveUser(ctx, username)
	if err != nil {
		return err
	}
	err = i.kc.SetPassword(
		ctx,
		accessToken,
		userID,
		i.kc.Realm,
		password,
		temporary,
	)
	if kcErr, ok := err.(*gocloak.APIError); ok && kcErr.Code == http.StatusNotFound {
		return iam.ErrUserNotFound
	} else if err != nil {
		return errors.Wrap(err, "keycloak")
	}
	return nil
}
