# Install ArgoCD using Helm with clean configuration
resource "helm_release" "argocd" {
  name       = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = "5.46.8"
  namespace  = "argocd"

  create_namespace = true
  timeout          = 600
  wait             = true
  atomic           = true

  # Minimal configuration for reliable deployment
  set {
    name  = "server.service.type"
    value = "LoadBalancer"
  }

  set {
    name  = "server.ingress.enabled"
    value = "false"
  }

  set {
    name  = "server.extraArgs[0]"
    value = "--insecure"
  }

  # Single replica for stability
  set {
    name  = "controller.replicas"
    value = "1"
  }

  set {
    name  = "server.replicas"
    value = "1"
  }

  set {
    name  = "repoServer.replicas"
    value = "1"
  }

  depends_on = [
    module.eks,
    helm_release.nginx_ingress
  ]
}

# Output for accessing ArgoCD
output "argocd_access" {
  description = "ArgoCD access information"
  value = <<-EOT

  🚀 ArgoCD GitOps Platform

  Once deployed, access ArgoCD at:
  1. Get Load Balancer URL:
     kubectl get svc -n argocd argocd-server -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'

  2. Get admin password:
     kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d

  3. Login to UI:
     Open http://<load-balancer-url> in browser
     Username: admin
     Password: <password-from-step-2>

  EOT
  depends_on = [helm_release.argocd]
}