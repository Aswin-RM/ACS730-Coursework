# ACS730 Lab 7 - Kubernetes CI/CD

## Overview
This lab deploys the existing Lab 4 Flask application to a local Kubernetes cluster created with Kind.

## Week 9 - Kubernetes Deployment
- Created the Kind cluster named acs730.
- Created the lab7 namespace.
- Built and deployed the existing Lab 4 Flask application.
- Configured a ConfigMap and Secret.
- Exposed the application through NodePort 30080.
- Configured readiness and liveness probes.
- Verified the application response and health endpoint.
- Scaled the deployment to three replicas and restored it to two.

## Week 10 - CI/CD

### CI workflow
The lab7-ci.yml workflow runs on GitHub-hosted runners for pull requests affecting Lab 7 files. It validates Kubernetes manifests using kubeconform.

### Deployment workflow
The lab7-deploy.yml workflow runs on the self-hosted EC2 runner when changes are pushed to main. It:
1. Checks out the repository.
2. Verifies restricted Kubernetes access.
3. Builds a Docker image tagged with the commit SHA.
4. Loads the image into Kind.
5. Applies the Kubernetes configuration.
6. Updates the deployment image.
7. Waits for the rollout to complete.
8. Checks the application health endpoint.
9. Collects diagnostics after deployment attempts.

The deployment workflow does not run on pull requests. Manual deployment is restricted to main.

## Kubernetes RBAC
The deployment uses the lab7-deployer ServiceAccount with a namespace-scoped Role and RoleBinding.

The account can manage Deployments, Services, and ConfigMaps and inspect relevant Pods, ReplicaSets, logs, and events. It cannot delete Deployments, read Secrets, create Pods, or list cluster nodes.

The restricted kubeconfig is stored outside the repository at ~/.kube/lab7-deployer.conf. Its token has a requested lifetime of 24 hours.

## GitHub-hosted versus self-hosted runners
A GitHub-hosted runner cannot directly reach the Kubernetes API server inside the local Kind cluster on the EC2 workstation. The self-hosted runner is used because it operates on the workstation that hosts the cluster.

## Self-hosted runner security risks and mitigations
A self-hosted runner executes workflow code on the workstation. Malicious workflow code could access local files, Docker, Kubernetes credentials, and AWS permissions available to the runner account.

Mitigations:
- Restrict who can push to main.
- Require pull request reviews.
- Run deployment jobs only from main.
- Use a namespace-scoped ServiceAccount instead of cluster-admin access.
- Keep kubeconfig files and tokens outside the Git repository.
- Limit Kubernetes permissions.
- Remove the runner after the lab.

- Residual risk: Anyone who can push to main or steals GitHub credentials can execute arbitrary code on the workstation as ec2-user, with access to LabRole and the Docker group (effectively root). These mitigations limit who can trigger the workflow, but they do not eliminate the runner's capabilities. An ephemeral runner or separate throwaway machine would reduce the risk.

## Deployment failure test and results
- Successful deployment: GitHub Actions built and loaded the image, completed the rollout, and received HTTP 200 from the health endpoint.
- Failure test: The readiness probe was deliberately changed to /not-a-real-path. Kubernetes could not mark the new pod Ready, and the deployment workflow failed at the rollout gate.
- Availability: The two previously healthy pods continued serving requests. The health endpoint returned HTTP 200 during the failed rollout.
- Evidence: Successful deployment, failed deployment, runner status, deployment logs, and rollback verification are saved under lab7/evidence/.

## Rollback
The kubectl rollout undo command was exercised after the failed deployment. The previous ReplicaSet revision also contained the incorrect readiness probe, so the rollback did not complete successfully. The live Deployment was restored by patching the readiness probe to /healthz. Both replicas became Ready and the health endpoint returned HTTP 200. The Git manifest must also be corrected through a pull request to prevent the failure from recurring.

## Cleanup
After collecting all evidence:
- Remove the self-hosted runner from GitHub and the workstation.
- Delete the Kind cluster.
- Remove unused Docker resources.
- Verify that the runner and cluster are removed.
- Stop the EC2 workstation and resize it to t3.micro, leaving it stopped. Do not terminate it.
