# Generative AI Stack

Doka Seca provides a comprehensive platform for generative AI, integrating tools for LLM request routing, inference, and
observability.

## Components Overview

Doka Seca's generative AI stack consists of several key components:

1. **agentgateway** or **LiteLLM** - For routing LLM/MCP/A2A requests or LLM requests
2. **kagent** - For managing agent-based workloads in Kubernetes
3. **agent-substrate** - For sandboxing and managing agentic AI environments
4. **Langfuse** or **Langtrace** - For LLM observability
5. **Kubeai/LLMKube** - For LLM inference:
   1. **vllm** - For local LLM inference
   2. **ollama** - For local LLM inference
6. **Kaito** - Operator that automates the AI/ML model inference or tuning workload in a Kubernetes cluster

## vllm

[vllm](https://github.com/vllm-project/vllm) is a high-performance LLM inference engine designed for efficient local inference.
Doka Seca utilizes vllm to run large language models locally with optimized resource usage.

## LiteLLM

[LiteLLM](https://github.com/BerriAI/litellm) provides a unified interface for working with various LLM providers.
Doka Seca uses LiteLLM to standardize API calls across different LLM services and implement intelligent request routing.

### LiteLLM Capabilities

- **Provider Agnostic**: Seamless switching between OpenAI, Anthropic, HuggingFace, and other LLM providers
- **Load Balancing**: Distribute requests across multiple models and providers
- **Fallbacks**: Automatically retry failed requests with alternative models
- **Cost Management**: Track and optimize LLM usage costs

## Langfuse

[Langfuse](https://langfuse.com/) is an open-source observability and analytics platform for LLM applications.
Doka Seca integrates Langfuse to provide comprehensive monitoring and tracing of LLM requests.

### Langfuse Capabilities

- **Request Tracing**: Track the flow of requests through your LLM application
- **Performance Monitoring**: Measure latency, token usage, and cost metrics
- **Quality Evaluation**: Evaluate responses against defined criteria
- **Analytics Dashboard**: Visualize patterns and identify optimization opportunities

## Langtrace

[Langtrace](https://docs.langtrace.ai/) is an open-source observability platform for LLM applications, similar to Langfuse.
Doka Seca offers Langtrace as an alternative to Langfuse for users seeking a different set of features or integrations.

## References

- [Langtrace Documentation](https://docs.langtrace.ai/)
- [LLMKube Documentation](https://llmkube.com/docs)
- [KubeAI Documentation](https://www.kubeai.org/)
- [Kaito Documentation](https://kaito-project.github.io/kaito/docs/)
- [vllm Documentation](https://github.com/vllm-project/vllm)
- [LiteLLM GitHub Repository](https://github.com/BerriAI/litellm)
- [Langfuse Documentation](https://docs.langfuse.com/)
- [Open Source LLMOps Stack](https://oss-llmops-stack.com/)
