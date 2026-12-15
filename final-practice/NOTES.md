The CloudWatch StatusCheckFailed alarm would have alerted me if the EC2 instance running the application had an instance-level health failure, although it does not directly detect Kubernetes Pod readiness failures.
I chose a threshold of 1 over two consecutive five-minute periods so that a sustained instance health failure triggers an alert rather than a brief transient issue.
