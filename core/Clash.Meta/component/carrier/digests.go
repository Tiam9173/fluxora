package carrier

import "runtime"

// The official Android 64-bit transports have 4 KiB PT_LOAD alignment.
// setup.dart pins hashes of the 16 KiB builds before linking the core.
var androidPsiphonSHA256, androidLyrebirdSHA256 string

func digests() map[string]string {
	switch runtime.GOOS + "/" + runtime.GOARCH {
	case "android/amd64":
		return map[string]string{
			"aether":              "a58d55fbb3d0bf518783bc8705b14095a6596aeee13cecb14db17b0061bef6b0",
			"lyrebird":            androidLyrebirdSHA256,
			"psiphon-tunnel-core": androidPsiphonSHA256,
		}
	case "android/arm":
		return map[string]string{
			"aether":              "5848b79c6a691f088cd09989031ea5dce1108ab35f40ac6085d7ecbfe32530a6",
			"lyrebird":            "b0325931ae3ee202baa3f283675afcd00c8f70795667f2c1bfe88359623023aa",
			"psiphon-tunnel-core": "970015b85c363127e8b8380f8311847571837e188b3a82844fa28dc864598045",
		}
	case "android/arm64":
		return map[string]string{
			"aether":              "116ba398d5fd83fd95732293a233ba5a5c25753620f1678ccbd096501cef72a1",
			"lyrebird":            androidLyrebirdSHA256,
			"psiphon-tunnel-core": androidPsiphonSHA256,
		}
	case "darwin/amd64":
		return map[string]string{
			"aether":              "48cc11f00f199a158e57d9205dd3720b764c2b1d45a891220cceb78866d2fe87",
			"lyrebird":            "206a933647f8f619a0451f90264901f41865a66601bcaf5e73d73e7b09130b69",
			"psiphon-tunnel-core": "aad9206cc3ed0bc831d9c01f8c88141c6d056be17c3c407460533066531c8a47",
		}
	case "darwin/arm64":
		return map[string]string{
			"aether":              "6a278eaf37ef74b8e6bf45debe29f9a516f2422aa141b99b088a978a246a9f74",
			"lyrebird":            "c148e596834899894796b94acb933bdb8822b4849b236f424d8ae17dbec4ef54",
			"psiphon-tunnel-core": "dfcd4473ba04d6f890524d1e128aeebab6852b5d74946572070d99b9778f56e5",
		}
	case "linux/amd64":
		return map[string]string{
			"aether":              "8b366350973bcc69608cd3fa784cf49e720b11b256b39a7a7e48734afadda968",
			"lyrebird":            "9a593a3dc9e02ad8110bf8df7c46b5e8a04566419fe8c2c6008e6d10b4b17b2a",
			"psiphon-tunnel-core": "0ffe5cf61bb12bf14310c1dd24ba6af0b15475baf52291121af793508129484f",
		}
	case "linux/arm64":
		return map[string]string{
			"aether":              "8fff0d95ba6c25ebe00cc9660554c50262480dea1c3de4047cff60967b1a816a",
			"lyrebird":            "26f86dd09f6b379adb96fe43ac97d50b301f33a61f853a64f55ca21f1ace6152",
			"psiphon-tunnel-core": "7cab04ebf82ceed76ae53b99c306db26233b80825b930e2e7288f07a4087387a",
		}
	case "windows/amd64":
		return map[string]string{
			"aether":              "c6d9c4d02a753360213726d200104216079729b46751f512c52559c131cd8cd0",
			"lyrebird":            "2fccd02a4aa4708f84b6379b22816dee90c2932917324deb646b918bc6bf88eb",
			"psiphon-tunnel-core": "5088a9936e0fac8dea9bedb35dbaea820ebfe7905f2b38f94512352fc67a24af",
		}
	default:
		return nil
	}
}
