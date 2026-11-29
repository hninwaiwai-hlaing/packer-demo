variable "owner" {
  type        = string
  description = "Owner tag to which the artifacts belong"
  default     = "hnin"
}
variable "aws_profile" {
  type        = string
  default     = "default"
  description = "AWS named profile used by Packer"
}
variable "aws_region" {
  type        = string
  description = "AWS Region for image"
  default     = "ap-northeast-1"
}
variable "aws_instance_type" {
  type        = string
  description = "Instance Type for Image"
  default     = "t3.micro"
}
