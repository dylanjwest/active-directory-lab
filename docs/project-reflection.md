# Project reflection

I built a small Windows domain lab to practice foundational help desk and junior IT administration tasks. I installed and configured a Windows Server domain controller, created Active Directory users, OUs, and security groups, and used PowerShell to automate account provisioning from a CSV file.

I then configured a Windows 10 Pro workstation, resolved DNS and connectivity issues, joined it to the domain, and verified a successful domain-user sign-in. Finally, I created a Group Policy Object for the Workstations OU, configured a workstation inactivity limit, and verified that the client received the policy.

The main lesson was how closely domain authentication depends on correct network and DNS configuration. I practiced isolating problems with `ping`, `ipconfig`, `nslookup`, PowerShell, and Group Policy reporting tools rather than changing unrelated settings.

Future projects could explore file-share permissions, additional workstation policies, or more advanced PowerShell automation.
