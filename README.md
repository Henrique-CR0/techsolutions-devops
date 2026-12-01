# Projeto DevOps — TechSolutions

**Equipe:** Henrique Carneiro Ribeiro e Lucas Pereira Vieitez  
**Repositório GitHub:** https://github.com/Henrique-CR0/techsolutions-devops  
**Imagem Docker Hub:** docker.io/henriquecr0/techsolutions

---

## 1. Arquitetura e Portas

| Ambiente / Stack | Projeto Compose | Serviços | Porta Local |
| :--- | :--- | :--- | :--- |
| **DEV** | `techsolutions-dev` | `app` (Nginx), `mysql:8.4` (interno + volume + secrets), `phpmyadmin` | `8080` (app), `8081` (phpMyAdmin) |
| **HML** | `techsolutions-hml` | `app` (imagem publicada por digest, sem build) | `8090` |
| **PROD** | `techsolutions-prod` | `app` (imagem publicada por digest, sem build) | `8092` |
| **Monitoramento** | `techsolutions-monitor` | `prometheus`, `grafana` | `9090` (Prometheus), `3000` (Grafana) |

---

## 2. Rastreabilidade de Versões e Imagens (Digests)

| Versão | Commit Git | Referência Imutável (Docker Hub) |
| :--- | :--- | :--- |
| `1.1.0` | `d82f731` | `henriquecr0/techsolutions@sha256:0138dbc5f9e2a9ec3f62424b4137d15883096056a850ab2000396c558f51c8d6` |
| `2.0.0` | `4ae4098` | `henriquecr0/techsolutions@sha256:b16a71b94949d8e0a2f44be5d94827bb28758a402bbe3e8a46392c40f1e96660` |

---

## 3. Evidências Executadas

1. **Integração Contínua (GitHub Actions — E1):**
   * Branch `release-2-0` criada com divergência proposital (`VERSION=2.0.0` vs `app/index.html=1.1.0`), resultando em falha esperada no PR (`43d34e0`).
   * Correção do marcador de versão (`12f38c2`), ajuste de retry no smoke test (`4ae4098`) e validação **verde** na `main`.
2. **Publicação e Promoção por Digest (E2):**
   * Implantação inicial da `1.1.0` em HML (`8090`) e PROD (`8092`).
   * Atualização isolada de HML para `2.0.0` enquanto PROD manteve `1.1.0`, seguida de promoção do mesmo digest para PROD.
3. **Rollback Automático (E3):**
   * Tentativa de deploy da candidata inválida `9.9.9` em HML rejeitada pelo `scripts/deploy.sh`, com restauração automática para `2.0.0`.
4. **Persistência, Backup e Restauração MySQL (E4):**
   * Registro `1 | Pedido integrador` criado em `pedidos_lab`, preservado após recriação do contêiner MySQL (`down` sem `-v`).
   * Dump exportado para `backups/pedidos_lab.sql` e restaurado na tabela separada `pedidos_lab_recuperada`.
5. **Diagnóstico e Monitoramento:**
   * Validação de resposta HTTP `404` em PROD (`8092`) e stack Prometheus (`1/1 UP`) + Grafana operacional.

---

## 4. Comandos Principais

    # Subir ambiente DEV
    docker compose -p techsolutions-dev up -d --build

    # Executar testes unitários
    python3 -m unittest discover -s tests -v

    # Deploy em HML / PROD por digest
    bash scripts/deploy.sh hml <IMAGEM@DIGEST> <VERSAO>
    bash scripts/deploy.sh prod <IMAGEM@DIGEST> <VERSAO>

    # Subir monitoramento
    docker compose -p techsolutions-monitor -f monitor/compose.monitor.yaml up -d
