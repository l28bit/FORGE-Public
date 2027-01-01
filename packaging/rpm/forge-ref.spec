%global forge_name forge-ref
# Clamp payload timestamps and build time when SOURCE_DATE_EPOCH is set.
%global clamp_mtime_to_source_date_epoch 1
%global use_source_date_epoch_as_buildtime 1

Name:           %{forge_name}
Version:        %{forge_version}
Release:        1%{?dist}
Summary:        FORGE reference application for Linux packaging qualification

License:        Apache-2.0
URL:            https://github.com/l28bit/FORGE-Public
Source0:        %{forge_name}-%{version}.tar.gz

BuildArch:      noarch
BuildRequires:  make
BuildRequires:  python3
BuildRequires:  systemd-rpm-macros

Requires:       python3 >= 3.9
Requires:       coreutils
Provides:       forge-ref = %{version}-%{release}
Conflicts:      forge-ref-legacy

%description
forge-ref is a self-contained command-line reference application used to
qualify RPM packaging, repository publication, upgrade, rollback, and
signature verification workflows. It reports version information, validates
configuration, and runs a deterministic health check.

%prep
%setup -q -n %{forge_name}-%{version}

%build
make build PYTHON=python3

%check
make check PYTHON=python3

%install
make install DESTDIR=%{buildroot} PREFIX=%{_prefix} SYSCONFDIR=%{_sysconfdir}/forge-ref

%files
%license LICENSE
%doc README.md NOTICE
%{_bindir}/forge-ref
%dir %{_datadir}/forge-ref
%{_datadir}/forge-ref/VERSION
%dir %{_datadir}/forge-ref/lib
%dir %{_datadir}/forge-ref/lib/forge_ref
%{_datadir}/forge-ref/lib/forge_ref/*.py
%{_mandir}/man1/forge-ref.1*
%config(noreplace) %{_sysconfdir}/forge-ref/config.ini
%dir %{_sysconfdir}/forge-ref

%changelog
* Wed Dec 30 2026 Christopher Jones <124682923+l28bit@users.noreply.github.com> - %{forge_version}-1
- Qualified packaging of the FORGE reference application.
