package cognito

import (
	"context"

	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
)

func (i *cognitoIAM) GetUserByID(ctx context.Context, id string) (*iam.User, error) {
	return i.GetUser(ctx, id)
}
