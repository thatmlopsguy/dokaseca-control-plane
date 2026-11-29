resource "helm_release" "cilium" {
  name       = "cilium"
  chart      = "cilium"
  repository = var.helm_repository
  version    = var.helm_version
  namespace  = "kube-system"
  lint       = true
  atomic     = true
  wait       = true

  set {
    name  = "ipam.mode"
    value = "kubernetes"
  }

  set {
    name  = "ingressController.service.type"
    value = "NodePort"
  }

  set {
    name  = "ingressController.service.insecureNodePort"
    value = var.port_configuration["http"].node_port
  }

  set {
    name  = "ingressController.service.secureNodePort"
    value = var.port_configuration["https"].node_port
  }

  set {
    name  = "ingressController.enabled"
    value = "true"
  }

  set {
    name  = "ingressController.default"
    value = "true"
  }

  set {
    name  = "ingressController.loadbalancerMode"
    value = "shared"
  }

  set {
    name  = "loadBalancer.l7.backend"
    value = "envoy"
  }

  set {
    name  = "nodePort.enabled"
    value = "true"
  }

  set {
    name  = "hubble.relay.enabled"
    value = "true"
  }

  set {
    name  = "hubble.ui.enabled"
    value = "true"
  }
}

# Helm's `wait` treats the cilium DaemonSet as ready while up to maxUnavailable
# agents are still failing, which leaves nodes NotReady/tainted and makes later
# installs (e.g. Argo CD pre-install hooks) hang. Wait for every agent and node.
resource "terraform_data" "wait_for_cilium" {
  count = var.wait_for_ready && var.kubeconfig_path != "" ? 1 : 0

  triggers_replace = {
    revision = helm_release.cilium.metadata[0].revision
  }

  provisioner "local-exec" {
    command = <<-EOT
      kubectl rollout status daemonset/cilium -n kube-system --timeout=${var.wait_timeout} && \
      kubectl wait --for=condition=Ready nodes --all --timeout=${var.wait_timeout}
    EOT
    environment = {
      "KUBECONFIG" = var.kubeconfig_path
    }
  }
}

data "kubernetes_service_v1" "cilium_ingress" {
  metadata {
    name      = "cilium-ingress"
    namespace = "kube-system"
  }

  depends_on = [helm_release.cilium]
}
