package keycloak

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"strings"

	"github.com/Nerzal/gocloak/v13"
	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
)

func (i *keyCloakIAM) Authorize(
	ctx context.Context,
	token string,
	permissions []string,
) (string, error) {
	parts := strings.Split(token, " ")
	if len(parts) != 2 || parts[0] != "Bearer" {
		return "", fmt.Errorf("malformed access token")
	}
	refreshToken, err := base64.URLEncoding.DecodeString(parts[1])
	if err != nil {
		return "", errors.Wrap(err, "base64")
	}
	jwt := &gocloak.JWT{}
	if err := json.Unmarshal(refreshToken, jwt); err != nil {
		return "", errors.Wrap(err, "json.Unmarshal")
	}
	result, err := i.kc.RetrospectToken(
		ctx,
		jwt.AccessToken,
		i.kc.ClientID,
		i.kc.ClientSecret,
		i.kc.Realm,
	)
	if err != nil {
		return "", errors.Wrap(err, "keycloak")
	} else if !gocloak.PBool(result.Active) {
		return "", iam.ErrTokenExpired
	}
	for _, perm := range permissions {
		found := false
		for _, p := range *result.Permissions {
			if *p.RSName == perm {
				found = true
				break
			}
		}
		if !found {
			return "", iam.ErrInsufficientPermissions
		}
	}
	accessToken := strings.Split(jwt.AccessToken, ".")[1]
	body, err := base64.RawStdEncoding.DecodeString(accessToken)
	if err != nil {
		return "", errors.Wrap(err, "base64 decode jwt access token")
	}
	var v struct {
		Sub string `json:"sub"`
	}
	if err := json.Unmarshal(body, &v); err != nil {
		return "", err
	}
	if v.Sub == "" {
		return "", errors.New("malformed keycloak token passed retrospection")
	}
	return v.Sub, nil
}
