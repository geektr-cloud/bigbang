# Startup

## Init Bootstrap Secrets

```bash
install -m 0644 /dev/stdin .mgcl.yaml <<EOF
db: .secret/mgcl.db
encryption_key_file: /home/geektr/.ssh/keys/geektr.co/geektr-v2
backup_to:
  - path:/mnt/geektr-secret/OpenTofu/bigbang.db
EOF

mgcl secret create bigbang
mgcl secret set bigbang/infra_id infra-gljzd2 --public
mgcl secret set bigbang/base_domain geektr.co --public

mgcl secret create cloudflare
mgcl secret set cloudflare/email --public
mgcl secret set cloudflare/account_id --public
mgcl secret set cloudflare/api_key

mgcl secret create aliyun
mgcl secret set aliyun/region --public
mgcl secret set aliyun/access_key --public
mgcl secret set aliyun/secret_key

mgcl secret create authorized_keys
mgcl secret set authorized_keys/geektr --public
mgcl secret set authorized_keys/... --public

mgcl secret list
```

## Ensure MgCl Working

```bash
alias tofu="mgcl run -- tofu"

tofu init
tofu apply
```
