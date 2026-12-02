# JankyBorders fork by Metal-Snake, installed as the command "borders".
class Jankyborders < Formula
  desc "Window border system for macOS with themes and dark/light mode support"
  homepage "https://github.com/Metal-Snake/JankyBorders"
  url "https://github.com/Metal-Snake/JankyBorders/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "727f5620af74471c28b475d1c9bcccf33b677d7c88fa2a9b27399223eae74085"
  license "GPL-3.0-only"
  head "https://github.com/Metal-Snake/JankyBorders.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on macos: :sonoma

  conflicts_with "felixkratz/formulae/borders", because: "both install the `borders` command"

  # The makefile links private macOS frameworks (SkyLight); Homebrew's
  # compiler shims would get in the way.
  env :std

  def install
    ENV.delete("CFLAGS")
    ENV.delete("LDFLAGS")
    system "make"
    # Ad-hoc signature, so macOS keeps permissions such as Accessibility
    # attached to the same binary.
    system "codesign", "--force", "-s", "-", "bin/borders"
    bin.install "bin/borders"
    man1.install "docs/borders.1"
    pkgshare.install "themes"
  end

  service do
    run opt_bin/"borders"
    environment_variables PATH: std_service_path_env, LANG: "en_US.UTF-8"
    keep_alive true
    process_type :interactive
    log_path var/"log/jankyborders/borders.out.log"
    error_log_path var/"log/jankyborders/borders.err.log"
  end

  def caveats
    <<~EOS
      Themes live in ~/.config/borders/themes. Example themes are installed
      to #{opt_pkgshare}/themes; copy them with
        mkdir -p ~/.config/borders/themes
        cp -R #{opt_pkgshare}/themes/* ~/.config/borders/themes/
      and pick one from a list with
        borders theme
      An existing bordersrc is still read, but deprecated: move it into the
      themes folder. Old configuration scripts are converted, not run.
    EOS
  end

  test do
    assert_match "borders-v#{version}", shell_output("#{bin}/borders --version")
  end
end
