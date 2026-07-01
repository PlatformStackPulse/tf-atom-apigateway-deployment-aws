# Unit Tests for tf-atom-apigateway-deployment-aws
#
# These tests use a mock provider — no real AWS calls are made.
# Assertions target plan-KNOWN values only (resource counts, module.this
# outputs, input pass-throughs). Computed attributes like the deployment
# ARN/id are unknown under a mock provider, so they are NOT asserted here.
#
# Run with:    terraform test -test-directory=tests/unit
# Run verbose: terraform test -test-directory=tests/unit -verbose

mock_provider "aws" {}

variables {
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  rest_api_id = "abc123def4"
  description = "unit-test deployment"
  triggers = {
    redeploy = "static-hash-value"
  }
}

# ---------------------------------------------------------------------------
# Test: module creates the deployment when enabled (the default).
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "enabled output should be true when the module is enabled."
  }

  assert {
    condition     = length(aws_api_gateway_deployment.this) == 1
    error_message = "Exactly one aws_api_gateway_deployment should be planned when enabled."
  }

  assert {
    condition     = aws_api_gateway_deployment.this[0].rest_api_id == "abc123def4"
    error_message = "Deployment must target the rest_api_id passed in."
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled.
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "enabled output should be false when the module is disabled."
  }

  assert {
    condition     = length(aws_api_gateway_deployment.this) == 0
    error_message = "No aws_api_gateway_deployment should be planned when disabled."
  }

  assert {
    condition     = output.id == null
    error_message = "id output should be null when the module is disabled."
  }
}
