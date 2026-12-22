.PHONY: fmt validate lint syntax
fmt:
	terraform -chdir=terraform/environments/dev fmt -recursive
validate:
	terraform -chdir=terraform/environments/dev init -backend=false
	terraform -chdir=terraform/environments/dev validate
lint:
	ansible-lint ansible/
syntax:
	ansible-playbook --syntax-check ansible/site.yml
