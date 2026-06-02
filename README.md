## ``Auto Recon Script :``

### ``Install Tools :``

```
go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest
go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest
go install -v github.com/projectdiscovery/naabu/v2/cmd/naabu@latest
go install github.com/projectdiscovery/katana/cmd/katana@latest
go install github.com/hahwul/dalfox/v2@latest
```

```
outfolder/
 ├── pentest-ground.com/
 │    ├── subfinder.txt
 │    ├── amass.txt
 │    ├── allsub.txt
 │    ├── dnsx.txt
 │    ├── httpx.txt
 │    ├── naabu.txt
 │    ├── katana.txt
 │    ├── params.txt
 │    └── dalfox.txt
```

### ``Testing Target :``

```
pentest-ground.com:4280
testphp.vulnweb.com
demo.testfire.net
securityonline.info
securitytoolkits.com
vvip-program.bssn.go.id
yycsnakes.com
```