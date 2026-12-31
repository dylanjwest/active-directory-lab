# Network and configuration notes

| Machine | Role | Internal lab IP |
|---|---|---|
| `DC01` | Windows Server domain controller and DNS | `192.168.10.10` |
| `CLIENT01` | Windows 10 Pro domain-joined workstation | `192.168.10.20` |

**Domain:** `homelab.local`  
**Internal VirtualBox network:** `AD-Lab`  
**Client DNS:** `192.168.10.10`  
**Workstation OU:** `Company\Workstations`  
**GPO:** `Workstation Security Policy`  
**GPO setting:** `Interactive logon: Machine inactivity limit` = `600` seconds.

Both VMs also use a NAT adapter for internet access. The internal adapter carries domain traffic. CLIENT01 uses DC01 for DNS to resolve Active Directory records.

## Validation commands

```powershell
ipconfig /all
Get-DnsClientServerAddress -AddressFamily IPv4
nslookup homelab.local
nslookup DC01.homelab.local
gpupdate /force
gpresult /r /scope computer
```

```cmd
whoami
echo %LOGONSERVER%
```

Expected domain-user validation results: `homelab\\jsmith` and `\\\\DC01`.

## Troubleshooting approach

1. Confirm both virtual machines are running.
2. Check internal adapter IP configuration on each machine.
3. Test IP connectivity to DC01.
4. Check which DNS server CLIENT01 is using.
5. Query DC01 directly, then test normal domain-name resolution.
6. Confirm DC01 is available before retrying domain authentication.

This configuration is for an isolated learning environment, not a production network.
