output "primary_volume_id" {
  description = "Primary EBS volume identifier"
  value       = aws_ebs_volume.primary.id
}

output "snapshot_id" {
  description = "Backup snapshot identifier"
  value       = aws_ebs_snapshot.backup.id
}

output "restored_volume_id" {
  description = "Recovered EBS volume identifier"
  value       = aws_ebs_volume.restored.id
}
