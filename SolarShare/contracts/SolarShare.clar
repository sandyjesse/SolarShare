;;; ===================================================
;;; SOLARSHARE - COMMUNITY SOLAR INVESTMENT PLATFORM
;;; ===================================================
;;; A blockchain-based platform for community-owned solar installations
;;; with fractional ownership and profit sharing mechanisms.
;;; Addresses UN SDG 7: Affordable and Clean Energy through decentralized solar.
;;; ===================================================

;; ===================================================
;; CONSTANTS AND ERROR CODES
;; ===================================================

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u900))
(define-constant ERR-INVALID-AMOUNT (err u901))
(define-constant ERR-INSUFFICIENT-FUNDS (err u902))
(define-constant ERR-PROJECT-NOT-FOUND (err u903))
(define-constant ERR-INVESTOR-NOT-FOUND (err u904))
(define-constant ERR-PROJECT-INACTIVE (err u905))
(define-constant ERR-FUNDING-COMPLETE (err u906))
(define-constant ERR-MIN-INVESTMENT (err u907))
(define-constant ERR-PROJECT-NOT-OPERATIONAL (err u908))
(define-constant ERR-ALREADY-CLAIMED (err u909))
(define-constant ERR-INVALID-INSTALLER (err u910))

;; Project Status
(define-constant STATUS-FUNDRAISING u1)
(define-constant STATUS-FUNDED u2)
(define-constant STATUS-CONSTRUCTION u3)
(define-constant STATUS-OPERATIONAL u4)
(define-constant STATUS-MAINTENANCE u5)
(define-constant STATUS-DECOMMISSIONED u6)

;; Solar Panel Types
(define-constant PANEL-MONOCRYSTALLINE u1)
(define-constant PANEL-POLYCRYSTALLINE u2)
(define-constant PANEL-THIN-FILM u3)

;; Installation Types
(define-constant INSTALL-ROOFTOP u1)
(define-constant INSTALL-GROUND-MOUNT u2)
(define-constant INSTALL-COMMUNITY-GARDEN u3)
(define-constant INSTALL-FLOATING u4)

;; Constants
(define-constant MIN-INVESTMENT u5000000) ;; 5 STX minimum
(define-constant PLATFORM-FEE-RATE u500) ;; 5%
(define-constant BLOCKS-PER-MONTH u4320)
(define-constant BLOCKS-PER-YEAR u52560)
(define-constant KWH-TO-STX-RATE u50000) ;; 0.05 STX per kWh

;; ===================================================
;; DATA STRUCTURES
;; ===================================================

;; Solar Projects
(define-map solar-projects
    { project-id: uint }
    {
        project-name: (string-ascii 150),
        location: (string-ascii 100),
        installer: principal,
        panel-type: uint,
        installation-type: uint,
        capacity-kw: uint, ;; Kilowatts * 100
        estimated-annual-kwh: uint,
        total-cost: uint,
        funding-target: uint,
        funds-raised: uint,
        min-investment: uint,
        expected-roi-annual: uint, ;; Percentage * 100
        project-status: uint,
        creation-date: uint,
        funding-deadline: uint,
        construction-start: (optional uint),
        operational-date: (optional uint),
        total-investors: uint,
        energy-generated-kwh: uint,
        revenue-distributed: uint,
        maintenance-fund: uint
    }
)

;; Solar Investors
(define-map solar-investors
    { investor: principal, project-id: uint }
    {
        investment-amount: uint,
        investment-date: uint,
        ownership-percentage: uint, ;; * 10000 for precision
        total-returns-claimed: uint,
        last-claim-date: uint,
        energy-credits: uint,
        is-active: bool
    }
)

;; Energy Production Records
(define-map energy-production
    { production-id: uint }
    {
        project-id: uint,
        recorder: principal,
        kwh-generated: uint,
        production-date: uint,
        weather-conditions: (string-ascii 50),
        equipment-efficiency: uint, ;; Percentage * 100
        maintenance-needed: bool,
        verified-by: (optional principal)
    }
)

;; Solar Installers
(define-map solar-installers
    { installer: principal }
    {
        company-name: (string-ascii 100),
        license-number: (string-ascii 50),
        specializations: (list 4 uint),
        projects-completed: uint,
        total-capacity-installed: uint,
        average-rating: uint, ;; 0-500 (5.0 * 100)
        certification-level: uint,
        insurance-coverage: uint,
        registration-date: uint,
        is-active: bool,
        contact-info: (string-ascii 200)
    }
)

;; Revenue Distributions
(define-map revenue-distributions
    { distribution-id: uint }
    {
        project-id: uint,
        distribution-date: uint,
        total-revenue: uint,
        kwh-sold: uint,
        price-per-kwh: uint,
        platform-fee: uint,
        maintenance-reserve: uint,
        investor-payout: uint,
        distribution-period: (string-ascii 20) ;; "MONTHLY", "QUARTERLY"
    }
)

;; Equipment Maintenance
(define-map maintenance-records
    { maintenance-id: uint }
    {
        project-id: uint,
        technician: principal,
        maintenance-date: uint,
        maintenance-type: (string-ascii 100),
        components-serviced: (list 5 (string-ascii 50)),
        cost: uint,
        efficiency-before: uint,
        efficiency-after: uint,
        next-maintenance-due: uint,
        issues-resolved: (string-ascii 300)
    }
)

;; Power Purchase Agreements
(define-map power-agreements
    { agreement-id: uint }
    {
        project-id: uint,
        buyer: principal,
        buyer-type: (string-ascii 50), ;; "UTILITY", "COMMERCIAL", "RESIDENTIAL"
        kwh-contracted: uint,
        price-per-kwh: uint,
        contract-duration-months: uint,
        start-date: uint,
        end-date: uint,
        is-active: bool,
        total-purchased: uint
    }
)

;; Green Certificates
(define-map green-certificates
    { certificate-id: uint }
    {
        project-id: uint,
        kwh-generated: uint,
        issue-date: uint,
        expiry-date: uint,
        certificate-value: uint,
        is-retired: bool,
        buyer: (optional principal),
        environmental-benefit: (string-ascii 200)
    }
)

;; ===================================================
;; DATA VARIABLES
;; ===================================================

(define-data-var next-project-id uint u1)
(define-data-var next-production-id uint u1)
(define-data-var next-distribution-id uint u1)
(define-data-var next-maintenance-id uint u1)
(define-data-var next-agreement-id uint u1)
(define-data-var next-certificate-id uint u1)
(define-data-var total-capacity-installed uint u0)
(define-data-var total-energy-generated uint u0)
(define-data-var platform-revenue uint u0)

;; ===================================================
;; PRIVATE FUNCTIONS
;; ===================================================

;; Calculate ownership percentage
(define-private (calculate-ownership (investment-amount uint) (total-funding uint))
    (if (> total-funding u0)
        (/ (* investment-amount u10000) total-funding)
        u0
    )
)

;; Calculate annual returns
(define-private (calculate-annual-returns (investment-amount uint) (roi-percentage uint))
    (/ (* investment-amount roi-percentage) u10000)
)

;; Validate panel type
(define-private (is-valid-panel-type (panel-type uint))
    (or (is-eq panel-type PANEL-MONOCRYSTALLINE)
        (or (is-eq panel-type PANEL-POLYCRYSTALLINE)
            (is-eq panel-type PANEL-THIN-FILM)))
)

;; Calculate energy production value
(define-private (calculate-energy-value (kwh uint) (price-per-kwh uint))
    (* kwh price-per-kwh)
)

;; Check if project is operational
(define-private (is-project-operational (project-id uint))
    (match (map-get? solar-projects { project-id: project-id })
        project-data
            (is-eq (get project-status project-data) STATUS-OPERATIONAL)
        false
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - PROJECT CREATION
;; ===================================================

;; Create solar project
(define-public (create-solar-project
    (project-name (string-ascii 150))
    (location (string-ascii 100))
    (panel-type uint)
    (installation-type uint)
    (capacity-kw uint)
    (estimated-annual-kwh uint)
    (total-cost uint)
    (expected-roi-annual uint)
    (funding-duration-months uint))
    
    (let (
        (project-id (var-get next-project-id))
        (installer-data (unwrap! (map-get? solar-installers { installer: tx-sender }) ERR-INVALID-INSTALLER))
        (funding-deadline (+ stacks-block-height (* funding-duration-months BLOCKS-PER-MONTH)))
    )
    
    (asserts! (get is-active installer-data) ERR-INVALID-INSTALLER)
    (asserts! (is-valid-panel-type panel-type) ERR-INVALID-AMOUNT)
    (asserts! (> capacity-kw u0) ERR-INVALID-AMOUNT)
    (asserts! (> total-cost u0) ERR-INVALID-AMOUNT)
    (asserts! (> estimated-annual-kwh u0) ERR-INVALID-AMOUNT)
    (asserts! (<= expected-roi-annual u3000) ERR-INVALID-AMOUNT) ;; Max 30% ROI
    
    ;; Create project
    (map-set solar-projects
        { project-id: project-id }
        {
            project-name: project-name,
            location: location,
            installer: tx-sender,
            panel-type: panel-type,
            installation-type: installation-type,
            capacity-kw: capacity-kw,
            estimated-annual-kwh: estimated-annual-kwh,
            total-cost: total-cost,
            funding-target: total-cost,
            funds-raised: u0,
            min-investment: MIN-INVESTMENT,
            expected-roi-annual: expected-roi-annual,
            project-status: STATUS-FUNDRAISING,
            creation-date: stacks-block-height,
            funding-deadline: funding-deadline,
            construction-start: none,
            operational-date: none,
            total-investors: u0,
            energy-generated-kwh: u0,
            revenue-distributed: u0,
            maintenance-fund: u0
        }
    )
    
    ;; Update installer stats
    (map-set solar-installers
        { installer: tx-sender }
        (merge installer-data {
            projects-completed: (+ (get projects-completed installer-data) u1)
        })
    )
    
    (var-set next-project-id (+ project-id u1))
    (ok project-id)
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - INVESTMENT
;; ===================================================

;; Invest in solar project
(define-public (invest-in-project (project-id uint) (investment-amount uint))
    (let (
        (project-data (unwrap! (map-get? solar-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        (existing-investment (map-get? solar-investors { investor: tx-sender, project-id: project-id }))
        (new-funds-raised (+ (get funds-raised project-data) investment-amount))
        (ownership-percent (calculate-ownership investment-amount (get funding-target project-data)))
    )
    
    (asserts! (is-eq (get project-status project-data) STATUS-FUNDRAISING) ERR-PROJECT-INACTIVE)
    (asserts! (>= investment-amount (get min-investment project-data)) ERR-MIN-INVESTMENT)
    (asserts! (<= new-funds-raised (get funding-target project-data)) ERR-FUNDING-COMPLETE)
    (asserts! (> stacks-block-height (get funding-deadline project-data)) ERR-PROJECT-INACTIVE)
    
    ;; Transfer investment to contract
    (try! (stx-transfer? investment-amount tx-sender (as-contract tx-sender)))
    
    ;; Update or create investor record
    (match existing-investment
        investor-data
        (map-set solar-investors
            { investor: tx-sender, project-id: project-id }
            (merge investor-data {
                investment-amount: (+ (get investment-amount investor-data) investment-amount),
                ownership-percentage: (+ (get ownership-percentage investor-data) ownership-percent)
            })
        )
        (begin
            (map-set solar-investors
                { investor: tx-sender, project-id: project-id }
                {
                    investment-amount: investment-amount,
                    investment-date: stacks-block-height,
                    ownership-percentage: ownership-percent,
                    total-returns-claimed: u0,
                    last-claim-date: u0,
                    energy-credits: u0,
                    is-active: true
                }
            )
            ;; Update project investor count
            (map-set solar-projects
                { project-id: project-id }
                (merge project-data {
                    total-investors: (+ (get total-investors project-data) u1)
                })
            )
        )
    )
    
    ;; Update project funding
    (map-set solar-projects
        { project-id: project-id }
        (merge project-data {
            funds-raised: new-funds-raised,
            project-status: (if (is-eq new-funds-raised (get funding-target project-data)) 
                              STATUS-FUNDED 
                              STATUS-FUNDRAISING)
        })
    )
    
    (ok ownership-percent)
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - PROJECT OPERATIONS
;; ===================================================

;; Start construction (installer only)
(define-public (start-construction (project-id uint))
    (let (
        (project-data (unwrap! (map-get? solar-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    
    (asserts! (is-eq tx-sender (get installer project-data)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get project-status project-data) STATUS-FUNDED) ERR-PROJECT-INACTIVE)
    
    ;; Update project status
    (map-set solar-projects
        { project-id: project-id }
        (merge project-data {
            project-status: STATUS-CONSTRUCTION,
            construction-start: (some stacks-block-height)
        })
    )
    
    (ok true)
    )
)

;; Mark project operational
(define-public (mark-operational (project-id uint))
    (let (
        (project-data (unwrap! (map-get? solar-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    
    (asserts! (is-eq tx-sender (get installer project-data)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get project-status project-data) STATUS-CONSTRUCTION) ERR-PROJECT-INACTIVE)
    
    ;; Update project status
    (map-set solar-projects
        { project-id: project-id }
        (merge project-data {
            project-status: STATUS-OPERATIONAL,
            operational-date: (some stacks-block-height)
        })
    )
    
    ;; Update total capacity
    (var-set total-capacity-installed (+ (var-get total-capacity-installed) (get capacity-kw project-data)))
    
    (ok true)
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - ENERGY PRODUCTION
;; ===================================================

;; Record energy production
(define-public (record-energy-production
    (project-id uint)
    (kwh-generated uint)
    (weather-conditions (string-ascii 50))
    (equipment-efficiency uint))
    
    (let (
        (project-data (unwrap! (map-get? solar-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        (production-id (var-get next-production-id))
    )
    
    (asserts! (is-eq tx-sender (get installer project-data)) ERR-NOT-AUTHORIZED)
    (asserts! (is-project-operational project-id) ERR-PROJECT-NOT-OPERATIONAL)
    (asserts! (> kwh-generated u0) ERR-INVALID-AMOUNT)
    (asserts! (<= equipment-efficiency u10000) ERR-INVALID-AMOUNT)
    
    ;; Record production
    (map-set energy-production
        { production-id: production-id }
        {
            project-id: project-id,
            recorder: tx-sender,
            kwh-generated: kwh-generated,
            production-date: stacks-block-height,
            weather-conditions: weather-conditions,
            equipment-efficiency: equipment-efficiency,
            maintenance-needed: (< equipment-efficiency u8000), ;; < 80% efficiency
            verified-by: none
        }
    )
    
    ;; Update project totals
    (map-set solar-projects
        { project-id: project-id }
        (merge project-data {
            energy-generated-kwh: (+ (get energy-generated-kwh project-data) kwh-generated)
        })
    )
    
    (var-set next-production-id (+ production-id u1))
    (var-set total-energy-generated (+ (var-get total-energy-generated) kwh-generated))
    
    (ok production-id)
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - REVENUE DISTRIBUTION
;; ===================================================

;; Distribute energy revenue
(define-public (distribute-revenue
    (project-id uint)
    (kwh-sold uint)
    (price-per-kwh uint))
    
    (let (
        (project-data (unwrap! (map-get? solar-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        (distribution-id (var-get next-distribution-id))
        (total-revenue (calculate-energy-value kwh-sold price-per-kwh))
        (platform-fee (/ (* total-revenue PLATFORM-FEE-RATE) u10000))
        (maintenance-reserve (/ (* total-revenue u1000) u10000)) ;; 10% for maintenance
        (investor-payout (- (- total-revenue platform-fee) maintenance-reserve))
    )
    
    (asserts! (is-eq tx-sender (get installer project-data)) ERR-NOT-AUTHORIZED)
    (asserts! (is-project-operational project-id) ERR-PROJECT-NOT-OPERATIONAL)
    (asserts! (> kwh-sold u0) ERR-INVALID-AMOUNT)
    
    ;; Transfer revenue to contract for distribution
    (try! (stx-transfer? total-revenue tx-sender (as-contract tx-sender)))
    
    ;; Record distribution
    (map-set revenue-distributions
        { distribution-id: distribution-id }
        {
            project-id: project-id,
            distribution-date: stacks-block-height,
            total-revenue: total-revenue,
            kwh-sold: kwh-sold,
            price-per-kwh: price-per-kwh,
            platform-fee: platform-fee,
            maintenance-reserve: maintenance-reserve,
            investor-payout: investor-payout,
            distribution-period: "MONTHLY"
        }
    )
    
    ;; Update project stats
    (map-set solar-projects
        { project-id: project-id }
        (merge project-data {
            revenue-distributed: (+ (get revenue-distributed project-data) investor-payout),
            maintenance-fund: (+ (get maintenance-fund project-data) maintenance-reserve)
        })
    )
    
    (var-set next-distribution-id (+ distribution-id u1))
    (var-set platform-revenue (+ (var-get platform-revenue) platform-fee))
    
    (ok investor-payout)
    )
)

;; Claim investor returns
(define-public (claim-returns (project-id uint) (distribution-id uint))
    (let (
        (investor-data (unwrap! (map-get? solar-investors { investor: tx-sender, project-id: project-id }) ERR-INVESTOR-NOT-FOUND))
        (distribution-data (unwrap! (map-get? revenue-distributions { distribution-id: distribution-id }) ERR-PROJECT-NOT-FOUND))
        (investor-share (/ (* (get investor-payout distribution-data) (get ownership-percentage investor-data)) u10000))
    )
    
    (asserts! (get is-active investor-data) ERR-INVESTOR-NOT-FOUND)
    (asserts! (is-eq (get project-id distribution-data) project-id) ERR-PROJECT-NOT-FOUND)
    (asserts! (> (get last-claim-date investor-data) (get distribution-date distribution-data)) ERR-ALREADY-CLAIMED)
    
    ;; Transfer investor share
    (try! (as-contract (stx-transfer? investor-share tx-sender tx-sender)))
    
    ;; Update investor record
    (map-set solar-investors
        { investor: tx-sender, project-id: project-id }
        (merge investor-data {
            total-returns-claimed: (+ (get total-returns-claimed investor-data) investor-share),
            last-claim-date: stacks-block-height
        })
    )
    
    (ok investor-share)
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - INSTALLER MANAGEMENT
;; ===================================================

;; Register as solar installer
(define-public (register-installer
    (company-name (string-ascii 100))
    (license-number (string-ascii 50))
    (specializations (list 4 uint))
    (certification-level uint)
    (insurance-coverage uint)
    (contact-info (string-ascii 200)))
    
    (begin
    (asserts! (is-none (map-get? solar-installers { installer: tx-sender })) ERR-INVALID-INSTALLER)
    (asserts! (> certification-level u0) ERR-INVALID-AMOUNT)
    
    ;; Register installer
    (map-set solar-installers
        { installer: tx-sender }
        {
            company-name: company-name,
            license-number: license-number,
            specializations: specializations,
            projects-completed: u0,
            total-capacity-installed: u0,
            average-rating: u400, ;; 4.0/5.0 default
            certification-level: certification-level,
            insurance-coverage: insurance-coverage,
            registration-date: stacks-block-height,
            is-active: true,
            contact-info: contact-info
        }
    )
    
    (ok true)
    )
)

;; ===================================================
;; READ-ONLY FUNCTIONS
;; ===================================================

;; Get project information
(define-read-only (get-project-info (project-id uint))
    (map-get? solar-projects { project-id: project-id })
)

;; Get investor information
(define-read-only (get-investor-info (investor principal) (project-id uint))
    (map-get? solar-investors { investor: investor, project-id: project-id })
)

;; Get installer information
(define-read-only (get-installer-info (installer principal))
    (map-get? solar-installers { installer: installer })
)

;; Calculate potential returns
(define-read-only (calculate-potential-returns (project-id uint) (investment-amount uint))
    (match (map-get? solar-projects { project-id: project-id })
        project-data
            (let (
                (ownership-percent (calculate-ownership investment-amount (get funding-target project-data)))
                (annual-returns (calculate-annual-returns investment-amount (get expected-roi-annual project-data)))
            )
                {
                    ownership-percentage: ownership-percent,
                    estimated-annual-returns: annual-returns,
                    payback-period-years: (if (> annual-returns u0) (/ investment-amount annual-returns) u0)
                }
            )
        {
            ownership-percentage: u0,
            estimated-annual-returns: u0,
            payback-period-years: u0
        }
    )
)

;; Get platform statistics
(define-read-only (get-platform-stats)
    {
        total-projects: (var-get next-project-id),
        total-capacity: (var-get total-capacity-installed),
        total-energy-generated: (var-get total-energy-generated),
        platform-revenue: (var-get platform-revenue),
        total-distributions: (var-get next-distribution-id)
    }
)

;; ===================================================
;; ADMIN FUNCTIONS
;; ===================================================

;; Update platform fee rate
(define-public (update-fee-rate (new-fee-rate uint))
    (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-fee-rate u1000) ERR-INVALID-AMOUNT) ;; Max 10%
    ;; Note: This would require updating the constant or using a variable
    (ok new-fee-rate)
    )
)

;; Emergency project pause
(define-public (emergency-pause (project-id uint))
    (let (
        (project-data (unwrap! (map-get? solar-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    
    (map-set solar-projects
        { project-id: project-id }
        (merge project-data { project-status: STATUS-MAINTENANCE })
    )
    
    (ok true)
    )
)