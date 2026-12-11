# Cow wisdom web server

## Prerequisites

```
sudo apt install fortune-mod cowsay -y
```

## How to use?

1. Run `./wisecow.sh`
2. Point the browser to server port (default 4499)

## CI/CD configuration

For image publishing and deployment on pushes to `main`, configure the
`DOCKERHUB_USERNAME` repository variable and the `DOCKERHUB_TOKEN` repository
secret. The token must be able to push images to the `wisecow` repository.
Without these settings, the workflow still builds and tests the image but skips
publishing and deployment. The deploy job also requires a self-hosted Linux x64
runner with `kubectl` access to the target Minikube cluster. Pull requests
build and test the image but do not publish or deploy it.

## What to expect?
![wisecow](https://github.com/nyrahul/wisecow/assets/9133227/8d6bfde3-4a5a-480e-8d55-3fef60300d98)

# Problem Statement
Deploy the wisecow application as a k8s app

## Requirement
1. Create Dockerfile for the image and corresponding k8s manifest to deploy in k8s env. The wisecow service should be exposed as k8s service.
2. Github action for creating new image when changes are made to this repo
3. [Challenge goal]: Enable secure TLS communication for the wisecow app.

## Expected Artifacts
1. Github repo containing the app with corresponding dockerfile, k8s manifest, any other artifacts needed.
2. Github repo with corresponding github action.
3. Github repo should be kept private and the access should be enabled for following github IDs: nyrahul
