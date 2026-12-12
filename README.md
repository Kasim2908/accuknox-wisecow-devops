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
`DOCKERHUB_USERNAME` repository variable and the `DOCKER_TOKEN` repository
secret. The token must be able to push images to the `wisecow` repository.
Without these settings, the workflow still builds and tests the image but skips
publishing and deployment. The deploy job also requires a self-hosted Linux x64
runner with `kubectl` access to the target Minikube cluster. Pull requests
build and test the image but do not publish or deploy it.

## Architecture and flow

The repository contains the Wisecow application and two standalone monitoring
scripts. The monitoring scripts are not invoked by the CI/CD workflow.

### CI/CD and deployment

```mermaid
flowchart TD
    Trigger["Push, pull request, or manual workflow run"] --> CI["CI: checkout, build image, and smoke-test"]
    CI --> Pass{"CI build and test passed?"}
    Pass -- No --> Failed["Workflow fails; CD does not run"]
    Pass -- Yes --> Main{"Non-PR run on main?"}
    Main -- No --> TestOnly["Build and test only"]
    Main -- Yes --> Credentials{"DOCKERHUB_USERNAME and DOCKER_TOKEN configured?"}
    Credentials -- No --> Skip["Publishing and CD are skipped"]
    Credentials -- Yes --> Login["Log in to Docker Hub"]
    Login --> Publish["Build and push latest and commit-SHA image tags"]
    Publish --> PushOK{"Image push succeeded?"}
    PushOK -- No --> Failed
    PushOK -- Yes --> Runner["Self-hosted Linux x64 runner"]
    Runner --> Cluster["Verify Minikube access and pushed image"]
    Cluster --> Apply["Apply Kubernetes deployment, service, and ingress"]
    Apply --> SetImage["Set deployment to the commit-SHA image"]
    SetImage --> Rollout["Wait for rollout and verify Kubernetes resources"]
```

The deploy job requires the CI job to succeed, a run on `main` that is not a
pull request, Docker Hub credentials, and an available self-hosted runner with
access to the target Minikube cluster. A failed image push also fails CI, so CD
will not proceed.

### Wisecow request path

```mermaid
flowchart LR
    Client["Browser or HTTP client"] -->|"HTTPS for wisecow.local"| Ingress["NGINX Ingress"]
    Ingress -->|"HTTP port 4499"| Service["Kubernetes Service"]
    NodePort["Node IP port 30499"] --> Service
    Service -->|"Selects pods labeled app=wisecow"| Pods["Deployment: 2 Wisecow pods"]
    Pods --> Container["Container runs wisecow.sh as non-root"]
    Container --> Listener["netcat listens on port 4499"]
    Listener --> Request["Read HTTP request"]
    Request --> Generate["fortune creates text; cowsay formats it"]
    Generate --> Escape["Escape HTML and prepare a preformatted response"]
```

The Ingress uses the `wisecow.local` host and the `wisecow-tls` secret. The
cluster must have an NGINX Ingress controller and that TLS secret configured.
The response follows the same network path back to the client.
Clients can also reach the Service through its NodePort, subject to cluster
network access. Kubernetes readiness and liveness probes check the container's
TCP port.

### Standalone monitoring scripts

```mermaid
flowchart LR
    User1["Run app_health_checker.py with a URL"] --> HTTP["Send HTTP GET and measure response"]
    HTTP --> AppResult["Print health and append to health_check.log"]
    HTTP -. "Can check Wisecow if reachable" .-> Wisecow["Wisecow Ingress or NodePort"]

    User2["Run system_health.sh on Linux"] --> Host["Read host CPU load, memory, disk, and processes"]
    Host --> HostResult["Print report and append to health_report.log"]
```

`app_health_checker.py` can monitor any reachable application URL; it is not
scheduled by this repository's workflow. `system_health.sh` reports metrics
for the Linux machine where it is run. Neither script is part of the Wisecow
container or the Kubernetes deployment.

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
