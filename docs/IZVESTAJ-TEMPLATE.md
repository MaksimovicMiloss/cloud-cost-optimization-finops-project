# Izveštaj: Cloud Cost Optimization - FinOps automatizacija (Infracost + OpenCost)

> Popuni ovaj template nakon što pokreneš projekat i uzmi screenshotove
> gde je naznačeno. Struktura prati zadate zahteve teme.

## 1. Opis/zadatak

Integrisan je Infracost u GitHub Actions tako da Pull Request dobija
procenu troškova Terraform izmena. Dodatno je na lokalni klaster (kind)
instaliran OpenCost radi praćenja potrošnje resursa kontejnera.

- Repozitorijum: `<link ka tvom GitHub repo-u>`
- PR korišćen za demonstraciju: `<link ka PR-u>`

## 2. Praktični rezultat

### 2.1 Pipeline procene cloud troškova (pre primene infrastrukture)

Opiši šta si menjao u `terraform/` (npr. povećan broj/tip web instanci,
uključen `db_multi_az`) i ubaci screenshot Infracost komentara na PR-u.

`[ SCREENSHOT: Infracost komentar na Pull Request-u ]`

### 2.2 Dashboard za troškove lokalnog klastera

Ubaci screenshot OpenCost UI-a (http://localhost:9090) sa prikazom
troškova po namespace-u (`team-frontend` vs `team-backend`).

`[ SCREENSHOT: OpenCost dashboard ]`

Opcionalno - izlaz `scripts/06-cost-report.sh`:

```
NAMESPACE                 PROCENJENI TROSAK (USD)
team-backend               <vrednost>
team-frontend               <vrednost>
```

## 3. Fokus

Opiši svojim rečima: FinOps, transparentnost troškova i optimizacija
cloud resursa - šta si konkretno naučio/primetio.

## 4. Alati

Terraform, Infracost, OpenCost, GitHub Actions, Kubernetes (kind, Helm,
Prometheus kao zavisnost OpenCost-a).

## 5. Očekivani ishod - refleksija

Odgovori kratko na sledeća pitanja (na osnovu sopstvenog eksperimenta):

1. Kolika je bila razlika u proceni troškova kada si promenio
   `web_instance_type` ili `db_multi_az` u Terraform kodu?
2. Koji namespace u lokalnom klasteru je "skuplji" i zašto (koji resursi
   ga čine skupljim - CPU, RAM, broj replika)?
3. Na koji način ovakav pipeline menja odluke koje bi DevOps/cloud
   inženjer doneo pre nego što infrastruktura uopšte bude primenjena?
