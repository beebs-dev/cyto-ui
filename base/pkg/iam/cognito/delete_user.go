package cognito

import (
	"context"

	"github.com/aws/aws-sdk-go/aws"
	"github.com/aws/aws-sdk-go/aws/awserr"
	"github.com/aws/aws-sdk-go/service/cognitoidentityprovider"
	"github.com/pkg/errors"
	"github.com/thavlik/alignmentanalyzer/base/pkg/iam"
	"go.uber.org/zap"
)

func (i *cognitoIAM) DeleteUser(ctx context.Context, username string) error {
	if _, err := i.cognito.AdminDeleteUserWithContext(
		ctx,
		&cognitoidentityprovider.AdminDeleteUserInput{
			Username:   aws.String(username),
			UserPoolId: aws.String(i.userPoolID),
		},
	); err != nil {
		if awsErr, ok := err.(awserr.Error); ok && awsErr.Code() == cognitoidentityprovider.ErrCodeUserNotFoundException {
			return iam.ErrUserNotFound
		}
		return errors.Wrap(err, "cognito")
	}
	i.log.Debug("deleted user",
		zap.String("username", username))
	return nil
}
