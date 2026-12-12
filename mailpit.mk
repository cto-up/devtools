# Mailpit catches every local dev email, Kratos's and the backend's; the inbox is
# http://localhost:8025. A consumer includes this file after its first target:
#
#   -include devtools/mailpit.mk
#
# core-lib's mailer refuses a server whose certificate it does not trust, so
# `runbackdev` gets SSL_CERT_FILE: the system's public roots plus Mailpit's
# localhost certificate. Nothing is added to the machine's own trust store.

DEV_MAIL_CA = $(CURDIR)/infra/dev/certs/ca-bundle.pem

dev-mail-cert: ## Create Mailpit's localhost certificate in infra/dev/certs
	@sh devtools/dev-mail-cert.sh

dev-infra kratosup runbackdev: dev-mail-cert
runbackdev: export SSL_CERT_FILE = $(DEV_MAIL_CA)

.PHONY: dev-mail-cert
