# Local gates. This role targets Windows hosts: functional molecule runs
# (create/converge/test) need Windows infra (WinRM) that is not available in
# this lab — molecule syntax + linters are the green local/CI gates. See
# README "Windows validation limits".
molecule-syntax:
	MOLECULE_TEST_ROLE=$(notdir $(CURDIR)) poetry run molecule syntax -s default
	MOLECULE_TEST_ROLE=$(notdir $(CURDIR)) poetry run molecule syntax -s docker

# Below targets need real Windows targets (Vagrant box with WinRM, or a
# provisioned Windows host) and are expected to fail without them.
molecule-libvirt:
	MOLECULE_TEST_ROLE=$(notdir $(CURDIR)) poetry run molecule test -s default

molecule-libvirt-converge:
	MOLECULE_TEST_ROLE=$(notdir $(CURDIR)) poetry run molecule converge -s default

molecule-docker:
	MOLECULE_TEST_ROLE=$(notdir $(CURDIR)) poetry run molecule test -s docker

# Galaxy release automation. API key lives in the pass backend and is synced
# to the GitHub repo secret GALAXY_API_KEY (used by .github/workflows/release.yml).
galaxy-secret:
	pass show psst/softasap/ansible/galaxy_api_key | gh secret set GALAXY_API_KEY -R softasap/$(notdir $(CURDIR))

galaxy-secret-check:
	gh secret list -R softasap/$(notdir $(CURDIR)) | grep -q GALAXY_API_KEY && echo "GALAXY_API_KEY present" || (echo "GALAXY_API_KEY missing — run: make galaxy-secret"; exit 1)
