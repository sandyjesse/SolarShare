# SolarShare - Community Solar Investment Platform

## Overview

**SolarShare** is a decentralized platform for community-owned solar installations. It enables fractional ownership, profit sharing, and transparent revenue distribution. The platform promotes **UN SDG 7: Affordable and Clean Energy** by providing decentralized, blockchain-based access to clean energy projects.

---

## Features

* Create, fund, and manage solar projects
* Fractional investment with minimum threshold
* Automatic tracking of ownership and ROI
* Revenue distribution from energy sales
* Energy production recording with efficiency tracking
* Installer registration and reputation system
* Maintenance and power purchase agreement (PPA) management
* Green certificate issuance for environmental benefits
* Platform-level statistics and reporting

---

## Data Structures

* **solar-projects**: Stores project details (status, cost, ROI, deadlines, capacity, revenue, etc.)
* **solar-investors**: Tracks investor contributions, ownership %, and returns
* **energy-production**: Records generation data (kWh, conditions, efficiency)
* **solar-installers**: Registry of verified installers with certifications and ratings
* **revenue-distributions**: Records monthly/quarterly revenue sharing
* **maintenance-records**: Logs maintenance activities and efficiency improvements
* **power-agreements**: Tracks PPAs with buyers (utilities, commercial, residential)
* **green-certificates**: Issues and manages renewable energy certificates

---

## Project Lifecycle

1. **Fundraising** – Investors contribute until funding target is met
2. **Funded** – Project reaches funding target
3. **Construction** – Installer begins building
4. **Operational** – Project generates and sells electricity
5. **Maintenance** – Ongoing monitoring and servicing
6. **Decommissioned** – End of project life cycle

---

## Key Functions

### Project Creation

* `create-solar-project(...)` – Create a new project (installer only)

### Investment

* `invest-in-project(project-id, investment-amount)` – Invest in a project

### Operations

* `start-construction(project-id)` – Mark project as under construction
* `mark-operational(project-id)` – Transition to operational status

### Energy Production

* `record-energy-production(...)` – Record kWh generated and conditions

### Revenue Distribution

* `distribute-revenue(project-id, kwh-sold, price-per-kwh)` – Allocate revenue
* `claim-returns(project-id, distribution-id)` – Investors claim their share

### Installer Management

* `register-installer(...)` – Register a solar installer

### Read-Only

* `get-project-info(project-id)` – Retrieve project details
* `get-investor-info(investor, project-id)` – Investor contribution info
* `get-installer-info(installer)` – Installer details
* `calculate-potential-returns(project-id, investment-amount)` – Estimate ROI
* `get-platform-stats()` – Aggregate statistics

### Admin

* `update-fee-rate(new-fee-rate)` – Update platform fee (owner only)
* `emergency-pause(project-id)` – Pause a project (owner only)

---

## Constants

* **MIN-INVESTMENT**: 5 STX
* **PLATFORM-FEE-RATE**: 5%
* **BLOCKS-PER-MONTH**: 4,320
* **BLOCKS-PER-YEAR**: 52,560
* **KWH-TO-STX-RATE**: 0.05 STX

---

## Error Codes

* `ERR-NOT-AUTHORIZED (900)` – Unauthorized action
* `ERR-INVALID-AMOUNT (901)` – Invalid amount specified
* `ERR-INSUFFICIENT-FUNDS (902)` – Not enough funds
* `ERR-PROJECT-NOT-FOUND (903)` – Project not found
* `ERR-INVESTOR-NOT-FOUND (904)` – Investor not found
* `ERR-PROJECT-INACTIVE (905)` – Project not active
* `ERR-FUNDING-COMPLETE (906)` – Funding already reached
* `ERR-MIN-INVESTMENT (907)` – Below minimum investment
* `ERR-PROJECT-NOT-OPERATIONAL (908)` – Project not operational
* `ERR-ALREADY-CLAIMED (909)` – Returns already claimed
* `ERR-INVALID-INSTALLER (910)` – Invalid installer
