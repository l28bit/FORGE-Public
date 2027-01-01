Name:           forge-refmod
Version:        1.0.0
Release:        1%{?dist}
Summary:        FORGE original reference kernel module packaging demonstration

License:        GPL-2.0-only
URL:            https://github.com/l28bit/FORGE-Public
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  gcc
BuildRequires:  make
BuildRequires:  kernel-devel
Requires:       kernel
Requires:       dkms

%description
Optional packaging demonstration for an original reference kernel module.
This package is not an NVIDIA driver and does not redistribute NVIDIA software.

%prep
%setup -q

%build
make -C /lib/modules/%(uname -r)/build M=%{_builddir}/%{name}-%{version} modules || \
  echo "kernel module build deferred to DKMS on the target kernel"

%install
mkdir -p %{buildroot}%{_usrsrc}/%{name}-%{version}
install -m 0644 forge_refmod.c Makefile dkms.conf %{buildroot}%{_usrsrc}/%{name}-%{version}/

%post
dkms add -m %{name} -v %{version} || true
dkms build -m %{name} -v %{version} || true
dkms install -m %{name} -v %{version} || true

%preun
dkms remove -m %{name} -v %{version} --all || true

%files
%{_usrsrc}/%{name}-%{version}/forge_refmod.c
%{_usrsrc}/%{name}-%{version}/Makefile
%{_usrsrc}/%{name}-%{version}/dkms.conf

%changelog
* Thu Dec 31 2026 Christopher Jones <124682923+l28bit@users.noreply.github.com> - 1.0.0-1
- Optional reference kernel module packaging demonstration.
