variable "name" {
  description = "The name for the devops module"
  type        = string
  nullable    = false
}

variable "account_id" {
  description = "The AWS account ID this module is provisioned under"
  type        = string
  nullable    = false
}

variable "region" {
  description = "The AWS region this module is provisioned in"
  type        = string
  nullable    = false
}

variable "copy_docker_repositories" {
  description = "A list of docker repositories to copy into AWS ECR"
  default     = []

  type = list(object({
    key  = string
    name = string
  }))
}

variable "copy_docker_images" {
  description = "A list of docker images to copy into AWS ECR"
  default     = []

  type = list(object({
    key        = string
    repository = string
    tag        = string
  }))
}

variable "repositories" {
  description = "A list of CI/CD project repository configurations"
  default     = []

  type = list(
    object({
      name           = string
      buildspec      = string
      hash_file_path = string

      git_provider = string // Bitbucket, GitHub
      git_repo     = string

      is_container = optional(bool, false)
      dockerfile   = optional(string, "")

      pipelines = optional(
        list(
          object({
            type        = optional(string, "complete") // complete, build, release, integration
            branch_name = optional(string, "develop")  // develop, main
          })
        ),
        [
          { type = "complete", branch_name = "develop" },
        ]
      )

      stages = optional(
        object({
          test = optional(
            object({
              unit = optional(bool, false)
              int  = optional(bool, false)
            }),
            { unit = false, int = false }
          )

          deploy = optional(
            object({
              test = optional(bool, false)
              qa   = optional(bool, false)
              prod = optional(bool, false)
            }),
            { test = false, qa = false, prod = false, }
          )
        }),
        {
          test = {
            unit = false
            int  = false
          }

          deploy = {
            test = false
            qa   = false
            prod = false
          }
        }
      )

      jobs = list(
        object({
          branch_name      = string # Must be one of: develop, main
          environment_name = string # Must be one of: local, test, qa, prod

          target_runtime  = optional(string, "") # e.g. node, go
          image           = optional(string, "aws/codebuild/standard:7.0")
          timeout         = optional(number, 5)
          working_dir     = optional(string, "")
          ssm_param_paths = optional(string, "")
          test_commands   = optional(list(string), [])

          # VPC where the CI job runs
          vpc_id                 = optional(string, "")
          vpc_subnets            = optional(list(string), [])
          vpc_security_group_ids = optional(list(string), [])

          action = string # Must be one of: build, deploy
          # If projects.jobs.action = build, must be one of: cloud, container, web
          # If projects.jobs.action = deploy, must be one of: cloud, container-app, container-db, web
          action_item                 = string
          upload_release_artifact_zip = optional(bool, false)

          # The following fields are required if
          # # projects.jobs.action = deploy and
          # # projects.jobs.action_item = container-app
          task_family                  = optional(string, "")
          task_role                    = optional(string, "")
          container_port               = optional(string, "")
          container_cpu                = optional(string, "")
          container_memory_reservation = optional(string, "")
          cluster_name                 = optional(string, "")
          service_name                 = optional(string, "")
          log_group_name               = optional(string, "")
          log_stream_prefix            = optional(string, "")

          # The following fields are required if
          # # projects.jobs.action = deploy and
          # # projects.jobs.action_item = web
          s3_host_bucket_name = optional(string, "")
          cdn_id              = optional(string, "")
        })
      )
    })
  )
}
