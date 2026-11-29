
## Note - 1

``` js
trivy image --timeout 20m --scanners vuln --severity HIGH,CRITICAL --format table $BackendImage 

trivy image --timeout 20m --scanners vuln --severity HIGH,CRITICAL --format table $FrontendImage
```

- This command is used to scan a Docker image for security vulnerabilities using a tool called Trivy.
- It helps identify whether your Docker image contains vulnerable operating system packages or application dependencies before deploying it.

## Note - 2

```js

docker pull python:3.12-slim
docker build --pull --no-cache -t $BackendImage .\backend
```

- Trivy reports 51 HIGH, 0 CRITICAL. The findings shown are in Debian OS packages; it reports 0 Python-package vulnerabilities. Some listed entries have no fixed version, so upgrading Python dependencies is unlikely to address them.

- Pull the latest base image and rebuild without cache. Your backend Dockerfile uses python:3.12-slim.

- for frontend:

```js

$FrontendImage = "devenvsatish/retailpulse-frontend:v3"

docker build --pull --build-arg VITE_API_BASE_URL=/api --tag $FrontendImage .\frontend
trivy image --timeout 20m --scanners vuln --severity HIGH,CRITICAL --exit-code 1 --format table $FrontendImage
```
