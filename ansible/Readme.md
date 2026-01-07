Para encriptar el vault 

    ansible-vault encrypt vars/credentials/vault.yml

Para ejecutar ansible playbook

    ansible-playbook create_users_mysql.yml --ask-vault-pass