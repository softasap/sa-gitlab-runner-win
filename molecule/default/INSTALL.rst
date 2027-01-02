*******
Vagrant driver installation guide (libvirt)
*******

Requirements
============

* Vagrant
* libvirt / QEMU-KVM and the vagrant-libvirt plugin
* python-vagrant
* **A Windows-capable target for this role**: the default scenario boots the
  ``gusztavvargadr/windows-server`` box (Windows Server, WinRM communicator
  built in) and drives it over WinRM. A Linux-only lab cannot run
  create/converge/verify for this role — ``molecule syntax`` is the only
  scenario action that works without Windows infra. See the README section
  "Windows validation limits".

Install
=======

.. code-block:: bash

    $ sudo pip install python-vagrant pywinrm
    $ vagrant plugin install vagrant-libvirt

The default molecule scenario uses the libvirt provider. Any other
vagrant-supported provider (virtualbox, parallels, vmware_desktop, ...)
can be selected via the ``provider.name`` setting in
``molecule/default/molecule.yml``.
