%global __provides_exclude_from ^%{_libdir}/epsonscan2/.*$
%global __requires_exclude ^lib(commonutility|es2command|es2fileformat|epsonscan2|epsonscansdk)\\.so.*$

Name:           epsonscan2
Version:        6.7.94.0
Release:        1%{?dist}
Summary:        Epson Scan 2 scanner utility
License:        LGPL-2.1-or-later
URL:            https://download-center.epson.com
Source0:        %{name}-%{version}-1.src.tar.gz
BuildRequires:  gcc
BuildRequires:  gcc-c++
BuildRequires:  cmake
BuildRequires:  qt6-qtbase-devel
BuildRequires:  boost-devel
BuildRequires:  libjpeg-turbo-devel
BuildRequires:  libpng-devel
BuildRequires:  libtiff-devel
BuildRequires:  zlib-devel
BuildRequires:  libusb1-devel
BuildRequires:  systemd-devel
Requires:       qt6-qtbase-gui

%description
Epson Scan 2 is the scanner application and SANE backend for Epson scanners.

For the list of supported printers, see:
https://download-center.epson.com

%prep
%autosetup -n %{name}-%{version}-1
sed -i 's|/tmp/build)|${CMAKE_BINARY_DIR}/out)|' CMakeLists.txt
sed -i '/^install(CODE/d' CMakeLists.txt

%build
%cmake
%cmake_build

%install
%cmake_install

install -d %{buildroot}%{_prefix}/lib/udev/rules.d
mv %{buildroot}/lib/udev/rules.d/60-epsonscan2.rules %{buildroot}%{_prefix}/lib/udev/rules.d/

install -d %{buildroot}%{_libdir}/sane
ln -s ../epsonscan2/libsane-epsonscan2.so %{buildroot}%{_libdir}/sane/libsane-epsonscan2.so.1
ln -s ../epsonscan2/libsane-epsonscan2.so %{buildroot}%{_libdir}/sane/libsane-epsonscan2.so.1.0.0

install -Dm644 desktop/rpm/x86_64/epsonscan2.desktop %{buildroot}%{_datadir}/applications/epsonscan2.desktop
sed -i 's|^Icon=.*|Icon=%{_libdir}/epsonscan2/Resources/Icons/escan2_app.png|' %{buildroot}%{_datadir}/applications/epsonscan2.desktop

rm -rf %{buildroot}%{_datadir}/doc/epsonscan2-*

%post
udevadm control --reload-rules >/dev/null 2>&1 || :

%postun
udevadm control --reload-rules >/dev/null 2>&1 || :

%files
%license COPYING LICENSE
%doc AUTHORS NEWS README
%{_bindir}/epsonscan2
%{_libdir}/epsonscan2/
%dir %{_libdir}/sane
%{_libdir}/sane/libsane-epsonscan2.so.*
%config(noreplace) %{_sysconfdir}/sane.d/dll.d/epsonscan2
%{_prefix}/lib/udev/rules.d/60-epsonscan2.rules
%{_datadir}/applications/epsonscan2.desktop

%changelog
