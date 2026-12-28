# Cloud Infrastructure • AWS

Laboratório de Terraform para planejar duas sub-redes privadas em zonas diferentes. O teste substitui o provedor AWS por dados simulados. Não usa chaves de acesso nem cria recursos na nuvem.

```mermaid
flowchart TD
  VPC[VPC 10.42.0.0/16] --> A[Zona A · 10.42.0.0/24]
  VPC --> B[Zona B · 10.42.1.0/24]
  A --> RT[Tabela de rotas internas]
  B --> RT
```

## Reproduzir

Com Terraform 1.9.8 e acesso ao registro de provedores, execute na raiz do projeto

```bash
terraform init -backend=false
terraform validate
terraform test
```

O primeiro teste planeja a topologia e verifica as zonas, endereços e desativação de IP público automático. O segundo verifica a rejeição de um prefixo fora de 10.0.0.0/8. Para praticar, troque o padrão para 10.63.0.0/16 e ajuste as expectativas do teste.

## Decisões

A região padrão é us-east-1. A saída private_networks relaciona cada zona ao seu CIDR. Não há NAT, Internet Gateway, máquina virtual ou rota externa. O security group de exemplo permite entrada TCP 443 das duas sub-redes e só teria efeito se associado a uma interface. A ordem das zonas reais pode mudar quando uma região ganha zonas. Fixe a seleção antes de manter cargas persistentes.

O fluxo automático executa somente validações. Um apply real exige conta AWS, revisão de custos e controle do estado. Nunca envie arquivos de estado, credenciais ou planos ao repositório.

[Portfólio](https://yansp1.github.io/)
