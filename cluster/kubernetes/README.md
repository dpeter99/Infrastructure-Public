The k8s resources that get deployed to the cluster



```mermaid
---
config:
  treeView:
    showIcons: true
  theme: 'base'
  themeVariables:
    treeView:
      labelColor: '#FFFFFF'
      lineColor: '#FFFFFF'
    background: '#BB2528'
    primaryTextColor: '#BB2528'
---
treeView-beta
    apps/ ## user facing apps
        3dprinting/ ## 3d printing related apps like spoolman
        default/
        media/ ## media management apps
    components/
    flux/
    system/
        flux-system/ ## fluxcd setup
        kube-system/ ## core deployments needed for basic k8s
        system-auth/ ## central authentication provider
        system-cert-mananger/ ## https cert management
        system-external-secrets/ ## 1pass secrets handling
        system-kopiur/ ## data backup
        system-longhorn/ ## node local storage
        system-network/
            envoy-gateway ## gateway api
    README.md
```