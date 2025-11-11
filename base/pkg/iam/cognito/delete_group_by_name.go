package cognito

import "context"

func (i *cognitoIAM) DeleteGroupByName(ctx context.Context, name string) error {
	// id and name are the same with cognito
	return i.DeleteGroup(ctx, name)
}
