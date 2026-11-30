Name:           vrcx-selinux
Version:        %{vrcx_version}
Release:        %{vrcx_release}
Summary:        SELinux policy for VRCX on Fedora
License:        MIT
URL:            https://github.com/nexryai/vrcx-repo
Source0:        vrcx.te
Source1:        vrcx.fc
BuildArch:      noarch
BuildRequires:  make
BuildRequires:  selinux-policy-devel
Requires:       vrcx = %{version}-%{release}
Requires:       selinux-policy-targeted
Requires(post): policycoreutils
Requires(postun): policycoreutils

%description
Targeted SELinux policy and file labels for the VRCX Wayland desktop client.

%prep
%setup -c -T
cp %{SOURCE0} %{SOURCE1} .

%build
make -f %{_datadir}/selinux/devel/Makefile vrcx.pp

%install
install -Dm0644 vrcx.pp %{buildroot}%{_datadir}/selinux/packages/vrcx.pp

%post
%selinux_modules_install -s targeted %{_datadir}/selinux/packages/vrcx.pp

%postun
if [ "$1" -eq 0 ]; then
    %selinux_modules_uninstall -s targeted vrcx
fi

%posttrans
if selinuxenabled; then
    restorecon -R /opt/VRCX
fi

%files
%{_datadir}/selinux/packages/vrcx.pp
