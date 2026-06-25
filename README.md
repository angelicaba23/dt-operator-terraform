# Dynatrace Operator — Terraform Deployment

Automatiza el despliegue del **Dynatrace Operator** en Kubernetes usando Terraform. Instala el Helm chart desde el registro público de ECR de Dynatrace y aplica el manifiesto `DynaKube` para configurar el agente de monitoreo.

---

## Requisitos

| Herramienta | Versión mínima |
|---|---|
| Terraform | >= 1.3 |
| Helm | >= 3.12 |
| kubectl | >= 1.25 |
| Acceso al cluster | Kubeconfig configurado |

### Providers de Terraform

| Provider | Fuente | Versión |
|---|---|---|
| helm | hashicorp/helm | ~> 2.13 |
| kubectl | gavinbunney/kubectl | ~> 1.14 |
| kubernetes | hashicorp/kubernetes | ~> 2.30 |

---

## Estructura del proyecto

```
terraform/
├── main.tf               # Recursos principales (namespace, helm release, dynakube)
├── providers.tf          # Configuración de providers
├── variables.tf          # Definición de variables
├── terraform.tfvars      # Valores de las variables (no commitear si tiene secretos)
└── dynakube.yaml         # ⚠️ Manifiesto DynaKube — debe estar en esta carpeta
```

> **Importante:** el archivo `dynakube.yaml` debe estar ubicado en la raíz de la carpeta `terraform/` junto a los demás archivos `.tf`. Terraform lo lee directamente con `file("${path.module}/dynakube.yaml")`. Si no existe, el plan fallará.

---

## Qué despliega

1. **Namespace `dynatrace`** — crea el namespace si no existe.
2. **Dynatrace Operator** — instala el Helm chart desde `oci://public.ecr.aws/dynatrace/dynatrace-operator` con recursos de CPU configurables para el CSI driver.
3. **DynaKube** — aplica el manifiesto `dynakube.yaml` una vez el Operator está listo.

---

## Variables

| Variable | Descripción | Default |
|---|---|---|
| `kubeconfig_path` | Ruta al archivo kubeconfig | `~/.kube/config` |
| `kube_context` | Contexto de kubectl a usar | `""` |
| `csidriver_server_cpu_request` | CPU request para csidriver.server | `40m` |
| `csidriver_server_cpu_limit` | CPU limit para csidriver.server | `40m` |
| `csidriver_provisioner_cpu_request` | CPU request para csidriver.provisioner | `50m` |
| `csidriver_provisioner_cpu_limit` | CPU limit para csidriver.provisioner | `50m` |

---

## Uso

### 1. Preparar el archivo `dynakube.yaml`

Coloca tu manifiesto `DynaKube` en la carpeta `terraform/`:

```
terraform/
└── dynakube.yaml   ← aquí
```

Un ejemplo mínimo de `dynakube.yaml`:

```yaml
apiVersion: dynatrace.com/v1beta1
kind: DynaKube
metadata:
  name: dynakube
  namespace: dynatrace
spec:
  apiUrl: https://<YOUR_ENVIRONMENT_ID>.live.dynatrace.com/api
  tokens: <YOUR_SECRET_NAME>
```

### 2. Configurar las variables

Edita el archivo `terraform.tfvars` con tus valores:

```hcl
kubeconfig_path                   = "~/.kube/config"
kube_context                      = "mi-cluster-context"
csidriver_server_cpu_request      = "40m"
csidriver_server_cpu_limit        = "40m"
csidriver_provisioner_cpu_request = "50m"
csidriver_provisioner_cpu_limit   = "50m"
```

### 3. Inicializar Terraform

```bash
terraform init
```

### 4. Revisar el plan

```bash
terraform plan
```

### 5. Aplicar

```bash
terraform apply
```

---

## Destruir el despliegue

```bash
terraform destroy
```

> Esto eliminará el Helm release, el manifiesto DynaKube y el namespace `dynatrace`.

---

## Notas

- El Helm release usa `atomic = true`, por lo que si la instalación falla hará **rollback automático**.
- El manifiesto DynaKube se aplica **después** del Operator gracias al `depends_on`, garantizando el orden correcto.
- El provider `gavinbunney/kubectl` se usa en lugar del provider oficial de Kubernetes porque maneja mejor los CRDs personalizados como `DynaKube`.
