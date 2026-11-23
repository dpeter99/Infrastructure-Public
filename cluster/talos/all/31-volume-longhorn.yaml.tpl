apiVersion: v1alpha1
kind: UserVolumeConfig
name: longhorn
provisioning:
  diskSelector:
    match: system_disk && disk.size >= {{ .Node.Data.diskSizeGB }}u * GB
  minSize: 50GiB
  grow: true