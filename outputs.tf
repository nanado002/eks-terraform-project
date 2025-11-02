# EKS Cluster Outputs
output "cluster_id" {
  description = "The ID of the EKS cluster"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "The endpoint of the EKS control plane"
  value       = module.eks.cluster_endpoint
}

output "cluster_security_group_id" {
  description = "The security group ID of the EKS control plane"
  value       = module.eks.cluster_security_group_id
}

# Networking Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnets" {
  description = "Public Subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnets" {
  description = "Private Subnet IDs"
  value       = aws_subnet.private[*].id
}

output "nat_gateway_ip" {
  description = "NAT Gateway IP Address"
  value       = aws_eip.nat.public_ip
}

# Load Balancer Outputs
output "load_balancer_dns" {
  description = "NGINX Ingress Load Balancer DNS"
  value = try(
    kubernetes_ingress_v1.test_app_ingress.status[0].load_balancer[0].ingress[0].hostname,
    "NGINX Load Balancer still provisioning..."
  )
}

# ArgoCD Outputs
output "argocd_load_balancer_dns" {
  description = "ArgoCD Load Balancer DNS"
  value = try(
    helm_release.argocd.name != "" ? "Run: kubectl get svc -n argocd argocd-server" : "ArgoCD not deployed"
  )
}

output "argocd_access_instructions" {
  description = "Instructions to access ArgoCD"
  value = <<-EOT

  🚀 ArgoCD GitOps Platform Access:

  1. Get ArgoCD Load Balancer URL:
     kubectl get svc -n argocd argocd-server -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'

  2. Get Admin Password:
     kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

  3. Login to ArgoCD UI:
     Open http://<argocd-lb-url> in your browser
     Username: admin
     Password: <password-from-step-2>

  4. Or use ArgoCD CLI:
     argocd login <argocd-lb-url> --username admin --password <password>
     argocd app list

  EOT
}

# Combined Application Info Output
output "application_access_info" {
  description = "Information to access deployed applications"
  value = <<-EOT

  📋 Application Access Information:

  🌐 NGINX Ingress Controller:
  - Load Balancer DNS: ${try(kubernetes_ingress_v1.test_app_ingress.status[0].load_balancer[0].ingress[0].hostname, "Provisioning...")}
  - Test: curl http://${try(kubernetes_ingress_v1.test_app_ingress.status[0].load_balancer[0].ingress[0].hostname, "LOAD_BALANCER_DNS")}

  🔄 ArgoCD GitOps:
  - Get URL: kubectl get svc -n argocd argocd-server
  - Get Password: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d

  🛠️ Cluster Management:
  - Update kubeconfig: aws eks update-kubeconfig --region ${var.region} --name ${var.cluster_name}
  - View nodes: kubectl get nodes
  - View all pods: kubectl get pods --all-namespaces

  EOT
}