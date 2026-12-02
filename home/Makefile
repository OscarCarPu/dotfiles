.phony: axeigo-forms-2026 ssh-lab windows-reboot celeste olympus wifi-oscar wifi-rcxg rescan-wifi

axeigo-forms-2026:
	cd /home/ocp/dev/axeigo/formularios/obradoiros && uv run main.py

ssh-lab:
	ssh ocp@ssh.lab-ocp.com

gv-api-pgcli:
	ssh -t ocp@ssh.lab-ocp.com "cd /home/ocp/docker/gv/gv-api && make pgcli-db"

claude-pgcli-prod:
	ssh -t ocp@ssh.lab-ocp.com "cd /home/ocp/docker/gv/gv-api && ~/.local/bin/claude"

rescan-wifi:
	nmcli device wifi list --rescan yes

# Fails with a message instead of letting nmcli try an SSID that isn't in range.
wifi-check = nmcli -t -f SSID device wifi list --rescan yes | grep -qxF '$(1)' \
	|| { echo "wifi '$(1)' not found in scan"; exit 1; }

wifi-oscar:
	@$(call wifi-check,Oscar)
	nmcli device wifi connect Oscar

# RCXG-Externos: WPA2-Enterprise EAP-TLS with the FNMT certificate, no server validation.
FNMT_CERT := /home/ocp/docs/personal/fnmt-cert
wifi-rcxg:
	@$(call wifi-check,RCXG-Externos)
	@nmcli -t -f NAME connection show | grep -qxF RCXG-Externos || nmcli connection add \
		type wifi con-name RCXG-Externos ifname '*' ssid RCXG-Externos \
		wifi-sec.key-mgmt wpa-eap 802-1x.eap tls \
		802-1x.identity "$$(openssl x509 -in $(FNMT_CERT)/cert.pem -noout -subject -nameopt multiline | sed -n 's/^ *commonName *= //p')" \
		802-1x.client-cert $(FNMT_CERT)/cert.pem 802-1x.private-key $(FNMT_CERT)/key.pem \
		802-1x.private-key-password-flags 4
	nmcli connection up RCXG-Externos

windows-reboot:
	@id=$$(efibootmgr | sed -n 's/^Boot\([0-9A-F]\{4\}\)\* Windows Boot Manager.*/\1/p'); \
	[ -n "$$id" ] || { echo "no Windows Boot Manager UEFI entry"; exit 1; }; \
	sudo efibootmgr -q -n $$id && loginctl reboot

celeste:
	/home/ocp/Games/Celeste/Celeste

olympus:
	/home/ocp/Games/Olympus/olympus
