# Cloud Cost Optimization: FinOps automatizacija pomoću Infracost-a i OpenCost-a

Projekat za temu **"Cloud Cost Optimization: FinOps automatizacija pomoću
Infracost-a i OpenCost-a"**. Pokriva oba dela zahteva:

1. **Infracost u GitHub Actions** - svaki Pull Request koji menja Terraform
   kod dobija automatski komentar sa procenom promene cloud troškova, *pre*
   nego što se infrastruktura primeni (`terraform apply`).
2. **OpenCost na lokalnom Kubernetes klasteru** - prati stvarnu potrošnju
   resursa (CPU/RAM) po podu/namespace-u/timu i pretvara je u procenjenu
   cenu, kroz ugrađeni dashboard.

Sve je napravljeno da se pokrene na **Ubuntu** operativnom sistemu.

---

## 1. Struktura projekta

```
cloud-cost-optimization-finops/
├── terraform/                  # Demo AWS infrastruktura (VPC, EC2, S3, RDS)
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── providers.tf
│   ├── versions.tf
│   └── terraform.tfvars.example
├── .github/workflows/
│   ├── infracost.yml           # generiše se komandom `infracost ci setup --ci-pipeline` (vidi sekciju 3)
│   └── terraform-checks.yml    # terraform fmt + validate na svakom PR-u
├── k8s/
│   ├── kind/kind-config.yaml   # Definicija lokalnog klastera (1 CP + 2 worker-a)
│   ├── prometheus/values.yaml  # Helm values za Prometheus (zavisnost OpenCost-a)
│   ├── opencost/values.yaml    # Helm values za OpenCost (custom pricing za on-prem)
│   └── workloads/              # Demo aplikacije u 2 namespace-a (frontend/backend)
├── scripts/
│   ├── 01-install-prerequisites.sh
│   ├── 02-create-cluster.sh
│   ├── 03-install-opencost.sh
│   ├── 04-deploy-sample-workloads.sh
│   ├── 05-open-dashboard.sh
│   ├── 06-cost-report.sh
│   └── 99-teardown.sh
├── docs/
│   └── IZVESTAJ-TEMPLATE.md    # Template za pisanje izveštaja o projektu
└── .gitignore
```

---

## 2. Dva nezavisna dela projekta

| Deo | Šta radi | Gde se izvršava |
|---|---|---|
| **Infracost + GitHub Actions** | Procena troškova Terraform koda *pre* primene, prikazana kao komentar na PR-u | GitHub Actions (u oblaku), ne zahteva stvaran AWS nalog |
| **OpenCost + lokalni klaster** | Praćenje stvarne potrošnje kontejnera i procena cene te potrošnje | Lokalno, na tvom Ubuntu računaru (kind klaster) |

Ova dva dela su namerno nezavisna: Infracost deo radi isključivo statičkom
analizom Terraform HCL koda (ne pokreće `terraform apply` i ne zahteva
AWS kredencijale), dok OpenCost deo radi isključivo na lokalnom klasteru i
ne zahteva nikakav cloud nalog.

---

## 3. Deo A: Infracost + GitHub Actions (procena pre primene)

> **Napomena o verziji:** Infracost je krajem 2025/početkom 2026. objavio
> potpuno novi CLI (v2+, repozitorijum `infracost/cli`). Stare komande
> (`infracost breakdown`, `infracost diff`, `infracost comment github`,
> `infracost configure`) su **uklonjene**. Uputstvo ispod prati **trenutno
> važeći** način rada (`infracost scan` / `infracost ci setup`). Ako
> negde naiđeš na stariji tutorijal sa `infracost breakdown`, on više ne
> radi na aktuelnoj verziji CLI-ja.

### 3.1 Kako radi

- `infracost scan` čita Terraform kod (HCL, direktno iz foldera - ne
  pokreće `terraform init`/`plan` i ne šalje cloud kredencijale) i
  procenjuje mesečni trošak resursa.
- `infracost ci setup --ci-pipeline` povezuje repozitorijum sa tvojim
  Infracost nalogom i **automatski generiše** ispravan
  `.github/workflows/infracost.yml` fajl za trenutnu verziju CLI-ja,
  zajedno sa potrebnim GitHub secret-om.
- Taj generisani workflow, na svakom Pull Request-u koji menja
  `terraform/`, objavljuje/ažurira komentar sa procenom promene
  mesečnog troška u odnosu na baznu granu.

### 3.2 Podešavanje (jednom po repozitorijumu)

1. Instaliraj Infracost CLI (radi to skripta `01-install-prerequisites.sh`,
   ili ručno prema [infracost.io/docs](https://www.infracost.io/docs/)).
2. Uloguj se (otvara browser, PKCE login - besplatno, bez kreditne kartice):
   ```bash
   infracost auth login
   ```
   Ako nemaš pristup browseru (npr. na udaljenom serveru):
   ```bash
   infracost auth login --oauth-use-device-flow
   ```
   Proveri da si ulogovan: `infracost auth whoami`
3. Napravi novi GitHub repozitorijum i push-uj ovaj projekat (`git init`,
   `git remote add origin ...`, `git push`).
4. Iz `terraform/` direktorijuma pokreni podešavanje CI-ja:
   ```bash
   cd terraform
   infracost ci setup --ci-pipeline
   ```
   Ovo te provede kroz povezivanje repozitorijuma i samo napravi
   `.github/workflows/infracost.yml` fajl (u korenu repoa) plus GitHub
   secret koji workflow koristi (`INFRACOST_CLI_AUTHENTICATION_TOKEN`).
   Ako imaš `gh` CLI ulogovan, secret se doda automatski; u suprotnom
   komanda ti pokaže tačnu vrednost da je sam dodaš u **Settings →
   Secrets and variables → Actions**.
5. Commit-uj generisani workflow fajl:
   ```bash
   git add .github/workflows/infracost.yml
   git commit -m "Add Infracost CI pipeline"
   git push
   ```

### 3.3 Testiranje

```bash
git checkout -b feature/vece-instance
# Promeni npr. web_instance_type u terraform/terraform.tfvars.example
# ili direktno default vrednost u terraform/variables.tf
git add .
git commit -m "Test: povecanje instance tipa radi Infracost demonstracije"
git push -u origin feature/vece-instance
```

Otvori Pull Request prema `main` granom u GitHub-u - Infracost će za
par desetina sekundi objaviti komentar sa procenom razlike u mesečnom
trošku (npr. koliko poskupljuje prelazak sa `t3.medium` na `t3.large`, ili
uključivanje `db_multi_az = true`).

Dobre izmene za demonstraciju velike razlike u ceni:
- `web_instance_count` (broj EC2 instanci)
- `web_instance_type` (t3.medium → t3.large / t3.xlarge)
- `db_multi_az` (false → true, udvostručuje cenu RDS instance)
- `db_allocated_storage_gb`

### 3.4 Lokalno testiranje (bez GitHub-a)

```bash
infracost scan terraform
infracost inspect --summary
```

### 3.5 Napomena o `.github/workflows/infracost.yml`

U ovom projektu taj fajl **namerno nije uključen** - vidi
`.github/workflows/README-infracost-workflow.md` za objašnjenje. Fajl
generiše komanda `infracost ci setup --ci-pipeline` (korak 4 iznad), jer
je vezan za tvoj konkretan nalog/repo i za tačnu verziju CLI-ja u trenutku
kad ga pokreneš.

---

## 4. Deo B: OpenCost na lokalnom Kubernetes klasteru

### 4.1 Preduslovi (Ubuntu)

Pokreni jednom:

```bash
chmod +x scripts/*.sh
./scripts/01-install-prerequisites.sh
```

Instalira Docker, `kubectl`, `kind`, Helm, Terraform i Infracost CLI. Ako je
Docker tek instaliran, odjavi se i ponovo prijavi (ili `newgrp docker`) da
tvoj korisnik dobije pristup Docker daemon-u bez `sudo`.

### 4.2 Kreiranje lokalnog klastera

```bash
./scripts/02-create-cluster.sh
```

Kreira `kind` klaster sa 1 control-plane i 2 worker čvora (naziv:
`finops-lab`).

### 4.3 Instalacija OpenCost-a (+ Prometheus)

```bash
./scripts/03-install-opencost.sh
```

Instalira:
- Prometheus (namespace `prometheus-system`) - obavezna zavisnost, prikuplja
  metrike potrošnje resursa.
- OpenCost (namespace `opencost`), podešen sa `provider: custom` i
  referentnim cenama po jedinici resursa (CPU/RAM/storage/mreža), pošto
  lokalni klaster nema pravi cloud billing API.

### 4.4 Postavljanje demo aplikacija

```bash
./scripts/04-deploy-sample-workloads.sh
```

Postavlja dva "tima" u odvojenim namespace-ima sa različitim zahtevima za
resurse (`team-frontend` - lagan nginx, `team-backend` - teži workload sa
više replika), da bi se u dashboard-u jasno videla razlika u trošku po timu.

### 4.5 Dashboard

```bash
./scripts/05-open-dashboard.sh
```

Otvara `http://localhost:9090` (OpenCost UI). Sačekaj 2-3 minuta nakon
deploy-a demo aplikacija da Prometheus prikupi dovoljno metrika pre nego
što brojevi postanu smisleni.

Opcioni brzi tekstualni izveštaj (u drugom terminalu, dok port-forward radi):

```bash
./scripts/06-cost-report.sh 1d
```

### 4.6 Gašenje/čišćenje

```bash
./scripts/99-teardown.sh
```

Briše kind klaster (i sve na njemu - Prometheus, OpenCost, demo workload-e).

---

## 5. Bezbednosne napomene

- `terraform/variables.tf` sadrži demo default lozinku za RDS
  (`db_password`) isključivo radi ilustracije - **nikad** je nemoj koristiti
  u realnom okruženju. Override-uj je preko `terraform.tfvars` (fajl je u
  `.gitignore`) ili `TF_VAR_db_password` promenljive okruženja.
- `admin_cidr` je podrazumevano `0.0.0.0/0` samo radi demonstracije - u
  realnom projektu ograniči SSH pristup na svoju IP adresu.
- Ovaj projekat je fokusiran na **procenu** troškova (Infracost) i
  **posmatranje** potrošnje (OpenCost). `terraform apply` nije neophodan
  da bi se zadatak ispunio - Infracost radi bez stvarnog AWS naloga jer
  parsira kod statički. Ako ipak želiš da uradiš `apply`, uradi to u
  sopstvenom test AWS nalogu i pazi na troškove.

---

## 6. Mapiranje na zahteve teme

| Zahtev iz teme | Gde je realizovano |
|---|---|
| Infracost u GitHub Actions, procena na PR-u | `infracost ci setup --ci-pipeline` generiše `.github/workflows/infracost.yml` (sekcija 3) |
| Terraform izmene | `terraform/*.tf` |
| OpenCost na lokalnom klasteru | `k8s/opencost/values.yaml`, `scripts/03-install-opencost.sh` |
| Praćenje potrošnje resursa kontejnera | `k8s/workloads/*.yaml`, OpenCost + Prometheus |
| Dashboard za troškove lokalnog klastera | OpenCost UI (`scripts/05-open-dashboard.sh`) |
| FinOps, transparentnost, optimizacija | Ceo pipeline: cena se vidi *pre* primene (Infracost) i *posle*, u produkciji (OpenCost) |

Za predaju/izveštaj, popuni `docs/IZVESTAJ-TEMPLATE.md`.
