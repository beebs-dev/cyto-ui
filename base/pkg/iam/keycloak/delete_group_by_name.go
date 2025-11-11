package keycloak

import (
	"context"

	"github.com/Nerzal/gocloak/v13"
	"github.com/pkg/errors"
)

func (i *keyCloakIAM) DeleteGroupByName(ctx context.Context, name string) error {
	accessToken, err := i.refreshAccessToken(ctx)
	if err != nil {
		return err
	}
	groups, err := i.kc.GetGroups(
		ctx,
		accessToken,
		i.kc.Realm,
		gocloak.GetGroupsParams{
			Search: gocloak.StringP(name),
		},
	)
	if err != nil {
		return errors.Wrap(err, "keycloak")
	}
	for _, group := range groups {
		if gocloak.PString(group.Name) == name {
			if err := i.kc.DeleteGroup(
				ctx,
				accessToken,
				i.kc.Realm,
				gocloak.PString(group.ID),
			); err != nil {
				return errors.Wrap(err, "keycloak")
			}
		}
	}
	return nil
}
