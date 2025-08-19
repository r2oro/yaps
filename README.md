# Yet Another Pet Store (YAPS)

Yet Another Pet Store (YAPS) is a simple IaaC example of API running in AWS. This project demonstrates the implementation of a basic pet store API using cloud-native technologies.

## Features

- RESTful API for managing pets.
- Deployed on AWS for scalability and reliability.
- Example of cloud-native application architecture.


### Deployment to AWS
Deploy the API to AWS using Terraform:

```bash
cd infra
terraform init
terraform apply -auto-approve
```


## API Endpoints

- `GET /pets` - List all pets.
- `POST /pets` - Add a new pet.
- `GET /pets/{id}` - Get details of a specific pet.
- `PUT /pets/{id}` - Update a pet's information.
- `DELETE /pets/{id}` - Remove a pet.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Inspired by cloud-native application examples.
- Built with ❤️ for learning and demonstration purposes.  