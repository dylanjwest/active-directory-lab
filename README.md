# Active Directory Home Lab | Help Desk Portfolio Project

A hands-on Windows domain lab demonstrating foundational **IT support and junior systems administration** skills. I configured a Windows Server domain controller, created and managed Active Directory accounts, automated user provisioning with PowerShell, joined a Windows workstation to the domain, and deployed a workstation security policy.

> **Recruiter quick view:** This page is the complete project walkthrough. Screenshots are embedded below so you can review the work without opening separate documents.

## Project at a glance

| Component | Configuration |
|---|---|
| Virtualization | Oracle VirtualBox |
| Server | Windows Server 2025 Standard Evaluation — `DC01` |
| Client | Windows 10 Pro — `CLIENT01` |
| Active Directory domain | `homelab.local` |
| Domain controller / DNS | `192.168.10.10` |
| Client internal IP | `192.168.10.20` |
| Group Policy Object | `Workstation Security Policy` |
| Policy configured | Lock workstation after 600 seconds of inactivity |

## What I built

- Installed Windows Server and promoted `DC01` to an Active Directory domain controller.
- Created the `homelab.local` domain and configured DNS.
- Built an OU structure for users, groups, workstations, and servers.
- Created department security groups and sample user accounts.
- Wrote and syntax-validated a PowerShell script to provision users from a CSV file.
- Joined `CLIENT01` to the domain and moved its computer account into `Company\Workstations`.
- Signed in to the workstation with a domain user and verified which domain controller authenticated the session.
- Created and linked a Group Policy Object to the Workstations OU, configured a 10-minute inactivity limit, and verified the policy on the client.

## Lab architecture

```mermaid
flowchart TB
    subgraph V["VirtualBox lab"]
      DC["DC01 — Windows Server<br/>AD DS + DNS<br/>192.168.10.10"]
      PC["CLIENT01 — Windows 10 Pro<br/>192.168.10.20"]
      DC <-->|"Internal network: AD-Lab"| PC
    end
    DC --> D["Active Directory domain<br/>homelab.local"]
    D --> OU["Company / Workstations OU"]
    OU --> GPO["Workstation Security Policy<br/>600-second inactivity limit"]
```

Both virtual machines also used a NAT adapter for internet connectivity. The internal adapter was used for domain communication. The client used DC01 for DNS so it could resolve Active Directory records.

## Project walkthrough and screenshots

### 1. Windows Server and network setup

**What this demonstrates:** Virtual machine setup, Windows Server installation, server configuration, and network fundamentals.

![Windows Server installed](screenshots/02-windows-server-installed.jpg)

![Server renamed](screenshots/03-server-renamed.jpg)

![VirtualBox network configuration](screenshots/04-virtualbox-network-configuration.jpg)

![DC01 static IP configuration](screenshots/05-dc01-static-ip.jpg)

![AD DS role installed](screenshots/06-adds-role-installed.jpg)

![Domain controller created](screenshots/07-domain-controller-created.jpg)

### 2. Active Directory structure and user provisioning

**What this demonstrates:** Directory organization, account administration, security groups, and PowerShell automation.

![Active Directory organizational units](screenshots/08-active-directory-organizational-units.jpg)

![Active Directory security groups](screenshots/09-active-directory-security-groups.jpg)

![IT user account](screenshots/10-it-user-account.jpg)

![HR user account](screenshots/11-hr-user-account.jpg)

![Sales user account](screenshots/12-sales-user-account.jpg)

![User security group membership](screenshots/13-user-security-group-membership.jpg)

![PowerShell AD environment](screenshots/14-powershell-ad-environment.jpg)

![PowerShell provisioning script syntax validation](screenshots/15-provisioning-script-syntax-check.jpg)

![PowerShell user provisioning](screenshots/16-powershell-user-provisioning.jpg)

![Automated Active Directory users](screenshots/17-automated-ad-users.jpg)

![Automated group membership](screenshots/18-automated-group-membership.jpg)

### 3. Workstation networking and domain join

**What this demonstrates:** Client configuration, DNS troubleshooting, and joining a Windows workstation to an Active Directory domain.

![CLIENT01 configuration](screenshots/19-client01-configuration.jpg)

![Windows installed on CLIENT01](screenshots/20-client01-windows-installed.jpg)

![CLIENT01 static IP](screenshots/21-client01-static-ip.jpg)

![CLIENT01 DNS resolution](screenshots/22-client01-dns-resolution.jpg)

![CLIENT01 successfully joined to the domain](screenshots/23-client01-domain-joined.jpg)

![CLIENT01 computer account in Active Directory](screenshots/24-client01-domain-computer-account.jpg)

![CLIENT01 in the Workstations OU](screenshots/25-client01-workstations-ou.jpg)

### 4. Domain authentication

**What this demonstrates:** Logging in with a domain account and confirming which domain controller authenticated the session.

![Domain user authentication](screenshots/26-domain-user-authentication.jpg)

![Domain controller authentication](screenshots/27-domain-controller-authentication.jpg)

Validation commands:

```cmd
whoami
echo %LOGONSERVER%
```

Observed results:

```text
homelab\jsmith
\\DC01
```

### 5. Group Policy

**What this demonstrates:** Creating, linking, configuring, applying, and verifying a centralized workstation security policy.

![Workstation security GPO](screenshots/28-workstation-security-gpo.jpg)

![Machine inactivity policy](screenshots/29-machine-inactivity-policy.jpg)

![CLIENT01 Group Policy update](screenshots/30-client01-group-policy-update.jpg)

![CLIENT01 applied GPO](screenshots/31-client01-applied-gpo.jpg)

The policy was configured at:

`Computer Configuration → Policies → Windows Settings → Security Settings → Local Policies → Security Options → Interactive logon: Machine inactivity limit`

The configured value was `600` seconds. On CLIENT01, I refreshed and verified the policy with:

```powershell
gpupdate /force
gpresult /r /scope computer
```

## Troubleshooting examples

| Issue | Investigation | Resolution |
|---|---|---|
| CLIENT01 could not reach DC01 | Checked internal IP addresses and tested connectivity | Corrected DC01's internal IP to `192.168.10.10`; ping then succeeded. |
| Domain name lookup failed | Compared DNS settings on both client adapters and queried DC01 directly | Configured the client to use DC01 (`192.168.10.10`) for DNS and verified domain name resolution. |
| Domain sign-in reported that the domain was unavailable | Checked whether the domain controller was running | Restarted DC01; the domain user was then able to sign in successfully. |

## Skills demonstrated

- **Windows administration:** Windows Server, Windows 10 Pro, VirtualBox, domain joining.
- **Identity and access:** Active Directory users, OUs, security groups, and domain authentication.
- **Networking:** IPv4 addressing, DNS, `ping`, `ipconfig`, and `nslookup`.
- **Automation:** PowerShell, CSV-based user provisioning, and script validation.
- **Endpoint management:** Group Policy creation, linking, refresh, and verification.
- **Help desk troubleshooting:** Isolating connectivity, DNS, and domain sign-in problems and validating fixes.

## Supporting files

- [`scripts/`](scripts/) — add the PowerShell provisioning script and a sanitized sample CSV here.
- [`docs/`](docs/) — supporting network/configuration notes and project reflection.

## Project scope

This is an educational home lab, not a production-ready domain design. I kept the scope focused on a complete first project demonstrating core help desk skills rather than building a large simulated enterprise. Future projects could explore file-share permissions, additional clients, or more advanced Group Policy settings.

---

**Security note:** Before publishing, inspect every screenshot and script to ensure no passwords, credentials, recovery keys, personal information, or other secrets are exposed.
