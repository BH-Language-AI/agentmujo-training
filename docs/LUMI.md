# LUMI worker — pristup i status

- **Service status:** https://status.lumi.csc.fi/ (provjeriti prije svakog runa;
  active incidents / scheduled maintenances)
- **SSH:** EFP certifikat, host `lumi-efp` (`<LUMI_USER>@efp.lumi.csc.fi`),
  ključ i cert su lokalni (`~/.ssh/`, nisu u gitu)
  (vrijedi ~1h, refresh preko službenog My-EuroHPC SSHCA portala)
- **Projektni dir:** `/project/<LUMI_PROJECT>/agentmujo/`
  (pravi ID živi samo u `$LUMI_PROJECT` envu na LUMI / skočnom čvoru)
- **Endpoint fingerprint:** provjeriti prema službenom LUMI fingerprintu
  prije prvog spajanja (mora se slagati)
