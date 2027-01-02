### ThinkPad X9 camera (IMX471)

Works out of the box on kernel 7.3+ with the libcamera packages from Ansible. Test with `cam -l` or `qcam`.

libcamera doesn't ship a tuning file for this sensor yet, so install this one to fix the green tint:

```sh
curl -fLo /tmp/imx471.yaml https://raw.githubusercontent.com/BenBJD/imx471-dkms/03f2087/imx471.yaml
sudo install -m644 /tmp/imx471.yaml /usr/share/libcamera/ipa/simple/
systemctl --user restart wireplumber
```
