# Install NGINX Ingress Controller using Helm
resource "helm_release" "nginx_ingress" {
  name       = "nginx-ingress"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  namespace  = "ingress-nginx"

  create_namespace = true

  set {
    name  = "controller.service.type"
    value = "LoadBalancer"
  }

  # Wait for EKS cluster to be fully ready
  depends_on = [
    module.eks
  ]
}

# Example Application to test the setup
resource "kubernetes_deployment" "test_app" {
  metadata {
    name      = "test-app"
    namespace = "default"
    labels = {
      app = "test-app"
    }
  }

  spec {
    replicas = 2

    selector {
      match_labels = {
        app = "test-app"
      }
    }

    template {
      metadata {
        labels = {
          app = "test-app"
        }
      }

      spec {
        container {
          image = "nginx:alpine"
          name  = "nginx"

          port {
            container_port = 80
          }
        }
      }
    }
  }

  depends_on = [helm_release.nginx_ingress]
}

resource "kubernetes_service" "test_app" {
  metadata {
    name      = "test-app"
    namespace = "default"
  }

  spec {
    selector = {
      app = "test-app"
    }

    port {
      port        = 80
      target_port = 80
    }

    type = "ClusterIP"
  }

  depends_on = [kubernetes_deployment.test_app]
}

# First, declare the data source at the root level
data "kubernetes_service" "nginx_ingress_controller" {
  metadata {
    name      = "nginx-ingress-nginx-ingress-controller"  # Default service name
    namespace = "ingress-nginx"
  }

  depends_on = [helm_release.nginx_ingress]
}

resource "kubernetes_ingress_v1" "test_app_ingress" {
  metadata {
    name      = "test-app-ingress"
    namespace = "default"
    annotations = {
      "kubernetes.io/ingress.class" = "nginx"
    }
  }

  spec {
    rule {
      http {
        path {
          path_type = "Prefix"
          path = "/"
          backend {
            service {
              name = kubernetes_service.test_app.metadata[0].name
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.nginx_ingress]
}
