Name:           vrcx-landguard
Version:        %{vrcx_version}
Release:        %{vrcx_release}
Summary:        Landlock profile for VRCX
License:        MIT
URL:            https://github.com/nexryai/vrcx-repo
Source0:        app.vrcx.yaml
BuildArch:      noarch
Requires:       landguard >= 0.1.0
Conflicts:      vrcx < %{version}-%{release}

%description
Filesystem access policy for launching VRCX with Landguard.

%install
install -Dm0644 %{SOURCE0} %{buildroot}%{_sysconfdir}/landguard/rules.d/app.vrcx.yaml

%files
%config(noreplace) %{_sysconfdir}/landguard/rules.d/app.vrcx.yaml
