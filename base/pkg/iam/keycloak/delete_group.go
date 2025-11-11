package keycloak

import (
	"context"
	"net/http"

	"github.com/Nerzal/gocloak/v13"
	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
)

func (i *keyCloakIAM) DeleteGroup(ctx context.Context, groupID string) error {
	accessToken, err := i.refreshAccessToken(ctx)
	if err != nil {
		return err
	}
	err = i.kc.DeleteGroup(
		ctx,
		accessToken,
		i.kc.Realm,
		groupID,
	)
	if kcErr, ok := err.(*gocloak.APIError); ok && kcErr.Code == http.StatusNotFound {
		return iam.ErrGroupNotFound
	} else if err != nil {
		return errors.Wrap(err, "keycloak")
	}
	return nil
}
