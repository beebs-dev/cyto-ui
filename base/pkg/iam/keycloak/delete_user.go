package keycloak

import (
	"context"
	"net/http"

	"github.com/Nerzal/gocloak/v13"
	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
	"go.uber.org/zap"
)

func (i *keyCloakIAM) DeleteUser(ctx context.Context, username string) error {
	accessToken, err := i.refreshAccessToken(ctx)
	if err != nil {
		return err
	}
	userID, err := i.resolveUser(ctx, username)
	if err != nil {
		return err
	}
	err = i.kc.DeleteUser(
		ctx,
		accessToken,
		i.kc.Realm,
		userID,
	)
	if kcErr, ok := err.(*gocloak.APIError); ok && kcErr.Code == http.StatusNotFound {
		return iam.ErrUserNotFound
	} else if err != nil {
		return errors.Wrap(err, "keycloak")
	}
	i.log.Debug("deleted user",
		zap.String("realm", i.kc.Realm),
		zap.String("username", username),
		zap.String("userID", userID))
	return nil
}
