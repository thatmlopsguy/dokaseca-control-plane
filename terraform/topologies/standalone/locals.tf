locals {
  name         = "ex-${replace(basename(path.cwd), "_", "-")}"
  env          = var.environment
  region       = var.region
  teams        = var.teams
  cloud        = var.cloud_provider
  domain       = var.domain_name
  cluster_type = var.cluster_type
  cluster_name = var.cluster_name
  addon_ring   = var.addon_ring

  kubernetes_distro  = var.kubernetes_distro
  kubernetes_version = var.kubernetes_version
  kubernetes_name    = "${var.cluster_type}-${var.environment}"
  kubeconfig_path    = "${dirname(dirname(dirname(path.cwd)))}/kubeconfigs/standalone/${var.environment}"

  gitops_addons_url      = "${var.gitops_org}/${var.gitops_addons_repo}"
  gitops_addons_basepath = var.gitops_addons_basepath
  gitops_addons_path     = var.gitops_addons_path
  gitops_addons_revision = var.gitops_addons_revision

  gitops_addons_extras_url      = "${var.gitops_org}/${var.gitops_addons_extras_repo}"
  gitops_addons_extras_basepath = var.gitops_addons_extras_basepath
  gitops_addons_extras_revision = var.gitops_addons_extras_revision

  gitops_workloads_url      = "${var.gitops_org}/${var.gitops_workloads_repo}"
  gitops_workloads_basepath = var.gitops_workloads_basepath
  gitops_workloads_path     = var.gitops_workloads_path
  gitops_workloads_revision = var.gitops_workloads_revision

  # Cluster labels
  # Argocd secret labels for cluster selector
  argocd_cluster_labels = merge({
    cloud        = local.cloud
    region       = local.region
    env          = local.env
    version      = local.kubernetes_version
    distro       = local.kubernetes_distro
    domain       = local.domain
    cluster_type = local.cluster_type
    cluster_name = local.cluster_name
    addon_ring   = local.addon_ring
  }, var.teams)


  # Addons
  # every time we add a new addon, we have to update the addons variable with a try function to avoid errors when the variable is not defined in terraform.tfvars
  oss_addons = {
    # artifacts
    enable_harbor      = try(var.addons.enable_harbor, false)      # TODO
    enable_chartmuseum = try(var.addons.enable_chartmuseum, false) # TODO
    # multi tenancy
    enable_capsule               = try(var.addons.enable_capsule, false)               # TODO
    enable_multi_tenant_operator = try(var.addons.enable_multi_tenant_operator, false) # TODO see https://docs.stakater.com/mto/1.6/installation/kubernetes.html
    # rbac
    enable_oauth2_proxy          = try(var.addons.enable_oauth2_proxy, false)          # TODO
    enable_authentik             = try(var.addons.enable_authentik, false)             # TODO
    enable_keycloak              = try(var.addons.enable_keycloak, false)              # TODO
    enable_authelia              = try(var.addons.enable_authelia, false)              # TODO
    enable_paralus               = try(var.addons.enable_paralus, false)               # TODO
    enable_rbac_manager          = try(var.addons.enable_rbac_manager, false)          # TODO
    enable_argo_cd_rbac_operator = try(var.addons.enable_argo_cd_rbac_operator, false) # TODO
    enable_openfga               = try(var.addons.enable_openfga, false)               # TODO
    # dashboard
    enable_headlamp           = try(var.addons.enable_headlamp, false)
    enable_helm_dashboard     = try(var.addons.enable_helm_dashboard, false)
    enable_komoplane          = try(var.addons.enable_komoplane, false)
    enable_altinity_dashboard = try(var.addons.enable_altinity_dashboard, false)
    enable_dapr_dashboard     = try(var.addons.enable_dapr_dashboard, false)
    enable_velero_ui          = try(var.addons.enable_velero_ui, false)
    enable_ocm_dashboard      = try(var.addons.enable_ocm_dashboard, false)
    enable_policy_reporter    = try(var.addons.enable_policy_reporter, false)
    enable_falcosidekick      = try(var.addons.enable_falcosidekick, false)
    enable_kiali              = try(var.addons.enable_kiali, false)
    enable_kafbat_ui          = try(var.addons.enable_kafbat_ui, false)
    enable_radar              = try(var.addons.enable_radar, false)
    # infrastructure
    enable_atlantis  = try(var.addons.enable_atlantis, false)
    enable_semaphore = try(var.addons.enable_semaphore, false)
    # fleet managers
    enable_kubefleet_hub_agent     = try(var.addons.enable_kubefleet_hub_agent, false)     # TODO see https://kubefleet-dev.github.io/website/
    enable_kubefleet_member_agent  = try(var.addons.enable_kubefleet_member_agent, false)  # TODO
    enable_open_cluster_management = try(var.addons.enable_open_cluster_management, false) # TODO see https://open-cluster-management.io/
    enable_gardener                = try(var.addons.enable_gardener, false)                # TODO
    enable_project_sveltos         = try(var.addons.enable_project_sveltos, false)         # TODO
    # ci/cd
    enable_tekton = try(var.addons.enable_tekton, false) # TODO
    # continuous delivery
    enable_kokumi = try(var.addons.enable_kokumi, false) # TODO see https://kokumi.dev/
    # gitops bridge create enable_argocd variable
    enable_argo_cd = try(var.addons.enable_argo_cd, false)
    # https://github.com/open-cluster-management-io/addon-contrib/blob/main/argocd-agent-addon/charts/argocd-agent-addon/Chart.yaml
    enable_argo_cd_agent = try(var.addons.enable_argo_cd_agent, false) # TODO
    enable_argo_rollouts = try(var.addons.enable_argo_rollouts, false)
    enable_argo_events   = try(var.addons.enable_argo_events, false)
    # developer experience
    enable_open_feature = try(var.addons.enable_open_feature, false)
    enable_openfunction = try(var.addons.enable_openfunction, false)
    # orchestration
    enable_capi_operator = try(var.addons.enable_capi_operator, false)
    enable_crossplane    = try(var.addons.enable_crossplane, false)
    enable_koreo         = try(var.addons.enable_koreo, false) # TODO
    # gitops promoter
    enable_argo_cd_image_updater = try(var.addons.enable_argo_cd_image_updater, false)
    enable_kargo                 = try(var.addons.enable_kargo, false)
    enable_gitops_promoter       = try(var.addons.enable_gitops_promoter, false)
    enable_gitops_reverser       = try(var.addons.enable_gitops_reverser, false) # TODO see https://github.com/ConfigButler/gitops-reverser
    # platform engineering
    enable_karpor = try(var.addons.enable_karpor, false)
    enable_kro    = try(var.addons.enable_kro, false)
    enable_dapr   = try(var.addons.enable_dapr, false)
    enable_choreo = try(var.addons.enable_choreo, false) # TODO
    enable_krateo = try(var.addons.enable_krateo, false) # TODO
    # messaging
    enable_strimzi           = try(var.addons.enable_strimzi, false)
    enable_nats              = try(var.addons.enable_nats, false)
    enable_rabbitmq_operator = try(var.addons.enable_rabbitmq_operator, false)
    # networking
    enable_metallb       = try(var.addons.enable_metallb, false)
    enable_kubevip       = try(var.addons.enable_kubevip, false)
    enable_gateway_api   = try(var.addons.enable_gateway_api, false)
    enable_envoy         = try(var.addons.enable_envoy, false)
    enable_kgateway      = try(var.addons.enable_kgateway, false)
    enable_istio         = try(var.addons.enable_istio, false)
    enable_ingress_nginx = try(var.addons.enable_ingress_nginx, false) # TODO deprecated
    enable_traefik       = try(var.addons.enable_traefik, false)
    enable_external_dns  = try(var.addons.enable_external_dns, false)
    enable_skupper       = try(var.addons.enable_skupper, false)
    # agents
    enable_alloy                  = try(var.addons.enable_alloy, false)
    enable_vector                 = try(var.addons.enable_vector, false)
    enable_fluentbit              = try(var.addons.enable_fluentbit, false)
    enable_opentelemetry_operator = try(var.addons.enable_opentelemetry_operator, false)
    # monitoring
    # apm /stacks
    enable_signoz                     = try(var.addons.enable_signoz, false)
    enable_uptrace                    = try(var.addons.enable_uptrace, false)
    enable_k8s_monitoring             = try(var.addons.enable_k8s_monitoring, false) # https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring
    enable_kube_prometheus_stack      = try(var.addons.enable_kube_prometheus_stack, false)
    enable_victoria_metrics_k8s_stack = try(var.addons.enable_victoria_metrics_k8s_stack, false)
    # alerts
    enable_alertmanager = try(var.addons.enable_alertmanager, false)
    enable_sloth        = try(var.addons.enable_sloth, false)
    # metrics
    enable_prometheus_adapter = try(var.addons.enable_prometheus_adapter, false)
    enable_metrics_server     = try(var.addons.enable_metrics_server, false)
    enable_thanos             = try(var.addons.enable_thanos, false)
    enable_cortex             = try(var.addons.enable_cortex, false)
    enable_mimir              = try(var.addons.enable_mimir, false)
    # logs
    enable_loki             = try(var.addons.enable_loki, false)
    enable_victoria_logs    = try(var.addons.enable_victoria_logs, false)
    enable_logging_operator = try(var.addons.enable_logging_operator, false)
    enable_opensearch       = try(var.addons.enable_opensearch, false)
    # dashboards
    enable_grafana          = try(var.addons.enable_grafana, false)
    enable_grafana_operator = try(var.addons.enable_grafana_operator, false)
    enable_pyrra            = try(var.addons.enable_pyrra, false)
    # tracing
    enable_tempo           = try(var.addons.enable_tempo, false)
    enable_jaeger          = try(var.addons.enable_jaeger, false)
    enable_victoria_traces = try(var.addons.enable_victoria_traces, false)
    # profiling
    enable_pyroscope = try(var.addons.enable_pyroscope, false)
    enable_parca     = try(var.addons.enable_parca, false)
    # security
    enable_secrets_store_csi_driver = try(var.addons.enable_secrets_store_csi_driver, false)
    enable_cert_manager             = try(var.addons.enable_cert_manager, false)
    enable_trust_manager            = try(var.addons.enable_trust_manager, false)
    enable_trivy                    = try(var.addons.enable_trivy, false)
    enable_trivy_operator           = try(var.addons.enable_trivy_operator, false)
    enable_sealed_secrets           = try(var.addons.enable_sealed_secrets, false)
    enable_external_secrets         = try(var.addons.enable_external_secrets, false)
    enable_vault                    = try(var.addons.enable_vault, false)
    enable_openbao                  = try(var.addons.enable_openbao, false)
    enable_kubearmor                = try(var.addons.enable_kubearmor, false)
    enable_falco                    = try(var.addons.enable_falco, false)
    enable_tetragon                 = try(var.addons.enable_tetragon, false)
    enable_tracee                   = try(var.addons.enable_tracee, false)
    enable_dependency_tracker       = try(var.addons.enable_dependency_tracker, false) # TODO
    enable_sonarqube                = try(var.addons.enable_sonarqube, false)
    # cost
    enable_opencost   = try(var.addons.enable_opencost, false)
    enable_kepler     = try(var.addons.enable_kepler, false)
    enable_kube_green = try(var.addons.enable_kube_green, false)
    enable_goldilocks = try(var.addons.enable_goldilocks, false)
    enable_kruise     = try(var.addons.enable_kruise, false)  # TODO see https://github.com/kruize/autotune
    enable_ballast    = try(var.addons.enable_ballast, false) # TODO see https://github.com/Tight-Line/ballast
    # compliance
    enable_kyverno           = try(var.addons.enable_kyverno, false)
    enable_kyverno_policies  = try(var.addons.enable_kyverno_policies, false)
    enable_polaris           = try(var.addons.enable_polaris, false)
    enable_connaisseur       = try(var.addons.enable_connaisseur, false)
    enable_policy_controller = try(var.addons.enable_policy_controller, false)
    # chaos engineering
    enable_litmus     = try(var.addons.enable_litmus, false)
    enable_chaos_mesh = try(var.addons.enable_chaos_mesh, false)
    # storage
    enable_rustfs           = try(var.addons.enable_rustfs, false)
    enable_openebs          = try(var.addons.enable_openebs, false)
    enable_minio            = try(var.addons.enable_minio, false)
    enable_rook_ceph        = try(var.addons.enable_rook_ceph, false)
    enable_longhorn         = try(var.addons.enable_longhorn, false)
    enable_seaweedfs        = try(var.addons.enable_seaweedfs, false)
    enable_piraeus_operator = try(var.addons.enable_piraeus_operator, false)
    # databases
    enable_cloudnative_pg      = try(var.addons.enable_cloudnative_pg, false)
    enable_clickhouse_operator = try(var.addons.enable_clickhouse_operator, false) # TODO
    enable_cloudbeaver         = try(var.addons.enable_cloudbeaver, false)         # TODO
    enable_mariadb_operator    = try(var.addons.enable_mariadb_operator, false)    # TODO
    enable_documentdb_operator = try(var.addons.enable_documentdb_operator, false) # TODO
    enable_mongodb_operator    = try(var.addons.enable_mongodb_operator, false)    # TODO
    enable_weaviate            = try(var.addons.enable_weaviate, false)            # TODO
    enable_milvus              = try(var.addons.enable_milvus, false)              # TODO
    # dora metrics
    enable_devlake    = try(var.addons.enable_devlake, false)
    enable_open_dora  = try(var.addons.enable_open_dora, false)
    enable_middleware = try(var.addons.enable_middleware, false) # TODO https://www.middlewarehq.com/
    # utilities
    enable_reloader                 = try(var.addons.enable_reloader, false)
    enable_reflector                = try(var.addons.enable_reflector, false)
    enable_k8s_replicator           = try(var.addons.enable_k8s_replicator, false)
    enable_kured                    = try(var.addons.enable_kured, false)
    enable_eraser                   = try(var.addons.enable_eraser, false)
    enable_k8s_image_swapper        = try(var.addons.enable_k8s_image_swapper, false)
    enable_spegel                   = try(var.addons.enable_spegel, false)
    enable_harbor_container_webhook = try(var.addons.enable_harbor_container_webhook, false)
    enable_fake_gpu_operator        = try(var.addons.enable_fake_gpu_operator, false) # TODO see https://github.com/run-ai/fake-gpu-operator
    enable_kuik                     = try(var.addons.enable_kuik, false)              # TODO see https://github.com/enix/kube-image-keeper
    enable_inspektor_gadget         = try(var.addons.enable_inspektor_gadget, false)  # TODO
    enable_kor                      = try(var.addons.enable_kor, false)
    enable_kwok                     = try(var.addons.enable_kwok, false) # TODO see https://github.com/kubernetes-sigs/kwok
    # scaling
    enable_keda              = try(var.addons.enable_keda, false)
    enable_keda_addons_http  = try(var.addons.enable_keda_addons_http, false)
    enable_keda_kaito_scaler = try(var.addons.enable_keda_kaito_scaler, false) # TODO
    # portal
    enable_backstage = try(var.addons.enable_backstage, false)
    # tests
    enable_report_portal = try(var.addons.enable_report_portal, false) # TODO
    enable_nbomber       = try(var.addons.enable_nbomber, false)       # TODO see https://nbomber.com/
    # workload manager
    enable_temporal       = try(var.addons.enable_temporal, false)       # TODO
    enable_airflow        = try(var.addons.enable_airflow, false)        # TODO
    enable_dagster        = try(var.addons.enable_dagster, false)        # TODO
    enable_argo_workflows = try(var.addons.enable_argo_workflows, false) # TODO
    # schedulers
    enable_kueue    = try(var.addons.enable_kueue, false)    # TODO
    enable_volcano  = try(var.addons.enable_volcano, false)  # TODO
    enable_yunikorn = try(var.addons.enable_yunikorn, false) # TODO
    # distributed computing
    enable_sail           = try(var.addons.enable_sail, false)           # TODO see https://github.com/lakehq/sail
    enable_kuberay        = try(var.addons.enable_kuberay, false)        # TODO
    enable_spark_operator = try(var.addons.enable_spark_operator, false) # TODO
    enable_slurm_operator = try(var.addons.enable_slurm_operator, false) # TODO
    # machine learning
    enable_hami              = try(var.addons.enable_hami, false)              # TODO see https://project-hami.io/
    enable_kaito             = try(var.addons.enable_kaito, false)             # TODO
    enable_llm_d             = try(var.addons.enable_llm_d, false)             # TODO see
    enable_ai_runway         = try(var.addons.enable_ai_runway, false)         # TODO see https://github.com/kaito-project/airunway
    enable_feast             = try(var.addons.enable_feast, false)             # TODO
    enable_kserve            = try(var.addons.enable_kserve, false)            # TODO
    enable_mlflow            = try(var.addons.enable_mlflow, false)            # TODO
    enable_seldon            = try(var.addons.enable_seldon, false)            # TODO
    enable_litellm           = try(var.addons.enable_litellm, false)           # TODO
    enable_litellm_operator  = try(var.addons.enable_litellm_operator, false)  # TODO see https://github.com/PalenaAI/litellm-operator and https://github.com/bbdsoftware/litellm-operator
    enable_langfuse          = try(var.addons.enable_langfuse, false)          # TODO
    enable_langfuse_operator = try(var.addons.enable_langfuse_operator, false) # TODO see https://langfuse-operator.palena.ai/
    enable_langtrace         = try(var.addons.enable_langtrace, false)         # TODO see https://www.langtrace.ai/
    enable_arize_phoenix     = try(var.addons.enable_arize_phoenix, false)     # TODO
    enable_vllm_stack        = try(var.addons.enable_vllm_stack, false)        # TODO
    enable_kubeflow_trainer  = try(var.addons.enable_kubeflow_trainer, false)
    enable_llmkube           = try(var.addons.enable_llmkube, false) # TODO see https://llmkube.com/
    enable_kubeai            = try(var.addons.enable_kubeai, false)  # TODO see https://www.kubeai.org/
    enable_kagenti           = try(var.addons.enable_kagenti, false) # TODO see https://github.com/kagenti/kagenti
    # agentic ai
    enable_gateway_api_inference = try(var.addons.enable_gateway_api_inference, false) # TODO see https://gateway-api-inference-extension.sigs.k8s.io/
    enable_kinference            = try(var.addons.enable_kinference, false)            # TODO see https://kinference.ai/
    enable_agent_sandbox         = try(var.addons.enable_agent_sandbox, false)         # TODO see https://github.com/kubernetes-sigs/agent-sandbox
    enable_openshell             = try(var.addons.enable_openshell, false)             # TODO see https://github.com/ai-openshell
    enable_agent_substrate       = try(var.addons.enable_agent_substrate, false)       # TODO see https://github.com/agent-substrate/substrate
    enable_kagent                = try(var.addons.enable_kagent, false)                # TODO see https://kagent.dev/
    enable_goose                 = try(var.addons.enable_goose, false)                 # TODO see https://goose-docs.ai/
    enable_agentgateway          = try(var.addons.enable_agentgateway, false)          # TODO see https://github.com/agentgateway/agentgateway
    # analytics
    enable_flink_operator = try(var.addons.enable_flink_operator, false) # TODO
    enable_superset       = try(var.addons.enable_superset, false)       # TODO
    enable_trino          = try(var.addons.enable_trino, false)          # TODO
    # disaster recovery
    enable_velero         = try(var.addons.enable_velero, false)         # TODO
    enable_brudi_operator = try(var.addons.enable_brudi_operator, false) # TODO see https://github.com/mittwald/brudi-operator
    enable_katafygio      = try(var.addons.enable_katafygio, false)      # TODO see https://github.com/bpineau/katafygio
    # incident management
    enable_oneuptime       = try(var.addons.enable_oneuptime, false)       # TODO
    enable_oneuptime_agent = try(var.addons.enable_oneuptime_agent, false) # TODO
  }

  # Enterprise
  enterprise_addons = {
    enable_kubecost                      = try(var.addons.enable_kubecost, false)                      # TODO
    enable_ngrok                         = try(var.addons.enable_ngrok, false)                         # TODO
    enable_codefresh                     = try(var.addons.enable_codefresh, false)                     # TODO
    enable_kubescape                     = try(var.addons.enable_kubescape, false)                     # TODO
    enable_clickstack                    = try(var.addons.enable_clickstack, false)                    # TODO
    enable_stash                         = try(var.addons.enable_stash, false)                         # TODO
    enable_castai                        = try(var.addons.enable_castai, false)                        # TODO
    enable_datadog                       = try(var.addons.enable_datadog, false)                       # TODO
    enable_vcluster                      = try(var.addons.enable_vcluster, false)                      # TODO
    enable_netbird                       = try(var.addons.enable_netbird, false)                       # TODO
    enable_nvidia_gpu_operator           = try(var.addons.enable_nvidia_gpu_operator, false)           # TODO
    enable_nvidia_device_plugin          = try(var.addons.enable_nvidia_device_plugin, false)          # TODO
    enable_nvidia_kai_scheduler          = try(var.addons.enable_nvidia_kai_scheduler, false)          # TODO
    enable_nvidia_dcgm_exporter          = try(var.addons.enable_nvidia_dcgm_exporter, false)          # TODO
    enable_nvidia_dynamo                 = try(var.addons.enable_nvidia_dynamo, false)                 # TODO see https://github.com/ai-dynamo/dynamo
    enable_amd_gpu_operator              = try(var.addons.enable_amd_gpu_operator, false)              # TODO see https://github.com/ROCm/gpu-operator
    enable_intel_device_plugins_operator = try(var.addons.enable_intel_device_plugins_operator, false) # TODO
    enable_intel_device_plugins_gpu      = try(var.addons.enable_intel_device_plugins_gpu, false)      # TODO
    enable_portkey_gateway               = try(var.addons.enable_portkey_gateway, false)               # TODO
  }

  # Azure
  azure_addons = {
    enable_azure_service_operator           = try(var.addons.enable_azure_service_operator, false)
    enable_azure_external_secrets           = try(var.addons.enable_azure_external_secrets, false)
    enable_azure_secrets_store_csi_provider = try(var.addons.enable_azure_secrets_store_csi_provider, false)
  }

  # AWS
  # https://aws-controllers-k8s.github.io/community/docs/community/services/
  aws_addons = {
    enable_aws_secrets_store_csi_provider = try(var.addons.enable_aws_secrets_store_csi_provider, false)
    enable_aws_karpenter                  = try(var.addons.enable_aws_karpenter, false)
    enable_aws_external_secrets           = try(var.addons.enable_aws_external_secrets, false)
    enable_aws_load_balancer_controller   = try(var.addons.enable_aws_load_balancer_controller, false)
    enable_aws_ebs_csi_driver             = try(var.addons.enable_aws_ebs_csi_driver, false)
    enable_aws_efs_csi_driver             = try(var.addons.enable_aws_efs_csi_driver, false)
    enable_aws_ack_eks_controller         = try(var.addons.enable_aws_ack_eks_controller, false)
    enable_aws_ack_s3_controller          = try(var.addons.enable_aws_ack_s3_controller, false)
    enable_aws_ack_rds_controller         = try(var.addons.enable_aws_ack_rds_controller, false)
    enable_aws_ack_sqs_controller         = try(var.addons.enable_aws_ack_sqs_controller, false)
    enable_aws_ack_sns_controller         = try(var.addons.enable_aws_ack_sns_controller, false)
  }

  # GCP
  gcp_addons = {
    enable_gcp_keda                       = try(var.addons.enable_gcp_keda, false)
    enable_gcp_external_secrets           = try(var.addons.enable_gcp_external_secrets, false)
    enable_gcp_secrets_store_csi_provider = try(var.addons.enable_gcp_secrets_store_csi_provider, false)
  }

  # Platform
  platform_addons = {
    enable_teams                     = try(var.addons.enable_teams, false)
    enable_gateway_class             = try(var.addons.enable_gateway_class, false)
    enable_kro_rgds                  = try(var.addons.enable_kro_rgds, false)
    enable_kyverno_internal_policies = try(var.addons.enable_kyverno_internal_policies, false)
    enable_crossplane_compositions   = try(var.addons.enable_crossplane_compositions, false)
    enable_kargo_addon_pipelines     = try(var.addons.enable_kargo_addon_pipelines, false)
  }

  addons = merge(
    local.oss_addons,
    local.enterprise_addons,
    local.azure_addons,
    local.aws_addons,
    local.gcp_addons,
    local.platform_addons,
    local.argocd_cluster_labels
  )

  # Secret Metadata Annotations
  addons_metadata = merge(
    {
      addons_repo_url      = local.gitops_addons_url
      addons_repo_basepath = local.gitops_addons_basepath
      addons_repo_path     = local.gitops_addons_path
      addons_repo_revision = local.gitops_addons_revision
    },
    {
      addons_extras_repo_url      = local.gitops_addons_extras_url
      addons_extras_repo_basepath = local.gitops_addons_extras_basepath
      addons_extras_repo_revision = local.gitops_addons_extras_revision
    },
    {
      workloads_repo_url      = local.gitops_workloads_url
      workloads_repo_basepath = local.gitops_workloads_basepath
      workloads_repo_path     = local.gitops_workloads_path
      workloads_repo_revision = local.gitops_workloads_revision
    },
  )

  argocd_helm_values = <<-EOT
    dex:
      enabled: false
    notifications:
      enabled: false
    global:
      addPrometheusAnnotations: true
    controller:
      logFormat: json
      metrics:
        enabled: true
    EOT

  argocd_apps = {
    addons    = var.argocd_files_config.load_addons ? file("${path.module}/bootstrap/addons.yaml") : ""
    workloads = var.argocd_files_config.load_workloads ? file("${path.module}/bootstrap/workloads.yaml") : ""
  }

  tags = {
    Blueprint  = local.name
    GithubRepo = "github.com/thatmlopsguy/dokaseca-control-plane"
  }
}
