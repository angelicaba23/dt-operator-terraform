# main.tf

resource "kubernetes_namespace" "dynatrace" {
  metadata {
    name = "dynatrace"
  }
}

resource "helm_release" "dynatrace_operator" {
  name       = "dynatrace-operator"
  repository = "oci://public.ecr.aws/dynatrace"
  chart      = "dynatrace-operator"
  namespace  = kubernetes_namespace.dynatrace.metadata[0].name
  atomic     = true

  set {
    name  = "csidriver.server.resources.requests.cpu"
    value = var.csidriver_server_cpu_request
  }
  set {
    name  = "csidriver.server.resources.limits.cpu"
    value = var.csidriver_server_cpu_limit
  }
  set {
    name  = "csidriver.provisioner.resources.requests.cpu"
    value = var.csidriver_provisioner_cpu_request
  }
  set {
    name  = "csidriver.provisioner.resources.limits.cpu"
    value = var.csidriver_provisioner_cpu_limit
  }

  depends_on = [kubernetes_namespace.dynatrace]
}

data "kubectl_file_documents" "dynakube" {
  content = file("${path.module}/dynakube.yaml")
}

resource "kubectl_manifest" "dynakube" {
  for_each  = data.kubectl_file_documents.dynakube.manifests
  yaml_body = each.value

  depends_on = [helm_release.dynatrace_operator]
}
