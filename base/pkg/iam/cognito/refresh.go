package cognito

import (
	"context"

	"github.com/pkg/errors"
)

func (i *cognitoIAM) Refresh(
	ctx context.Context,
	refreshToken string,
) (string, error) {
	return "", errors.New("unimplemented cognito refresh token method")
}
