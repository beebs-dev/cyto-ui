package cognito

import (
	"context"

	"github.com/pkg/errors"
)

func (i *cognitoIAM) ExtractRefreshToken(
	ctx context.Context,
	accessToken string,
) (string, error) {
	header, err := retrieveAuthHeader(accessToken)
	if err != nil {
		return "", errors.Wrap(err, "retrieveAuthHeader")
	}
	return header.RefreshToken, nil
}
