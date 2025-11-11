package keycloak

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"strings"

	"github.com/Nerzal/gocloak/v13"
	"github.com/pkg/errors"
)

func (i *keyCloakIAM) ExtractRefreshToken(
	ctx context.Context,
	accessToken string,
) (string, error) {
	parts := strings.Split(accessToken, " ")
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
	return jwt.RefreshToken, nil
}
