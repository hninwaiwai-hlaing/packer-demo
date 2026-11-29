# Packer plugin
https://developer.hashicorp.com/packer/integrations/hashicorp/amazon

#### Install Packer with asdf
```
asdf plugin add packer https://github.com/asdf-community/asdf-hashicorp.git
asdf install packer latest
asdf global packer latest

# Verify
asdf current packer
packer --version
```

#### Install packer plugin
```
packer plugins install github.com/hashicorp/amazon

# Verify
packer plugins installed
```

#### Build Packer Image
```
packer build -var-file="variables.pkrvars.hcl" .
```

#### Packer Commands
```
packer init .
packer fmt .
packer validate .
packer build .
```