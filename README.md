# Yet Another Pet Store (YAPS)

Yet Another Pet Store (YAPS) is a simple IaaC example of API running in AWS. This project demonstrates the implementation of a basic pet store API using cloud-native technologies.

## Features

- RESTful API for managing pets.
- Deployed on AWS for scalability and reliability.
- Example of cloud-native application architecture.

### Requirements
- Terraform
- AWS Account
- jq
### Deployment to AWS
Deploy the API to AWS using Terraform:

```bash
export PETS_ADMIN_USER_EMAIL="your-email"
export PETS_ADMIN_USER_PASSWORD="Passw0rd!"
cd lambda_function
zip ../lambda_function.zip lambda_function.py
cd ../infra
terraform init
terraform apply -auto-approve
./get_token.sh # To obatin bearer token
```


## API Endpoints

- `GET /pets` - List all pets.
- `POST /pets` - Add/update list of pets.
- `GET /pets/{id}` - Get details of a specific pet.
- `PUT /pets/{id}` - Create/update specific pet.
- `DELETE /pets/{id}` - Remove a pet.

## Acknowledgments

- Inspired by cloud-native application examples.
- Built with ❤️ for learning and demonstration purposes.  