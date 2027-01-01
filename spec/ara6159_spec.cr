require "./spec_helper"

describe Ara6159 do
  it "calculates the deterministic demo" do
    r = Ara6159.demo
    r[0].should be_close(13.0, 0.01)
    r[1].should be_close(1.4444444444444444, 0.01)
    r[2].should be_close(14.0, 0.01)
    r[3].should be_close(27.77777777777778, 0.01)
  end

  it "matches a hand-checked case" do
    # remaining 20-5=15; needed 15/5=3; projected 5+2*5=15; progress 25%
    r = Ara6159.calculate(20.0, 5.0, 2.0, 5.0, 1)
    r[0].should be_close(15.0, 0.01)
    r[1].should be_close(3.0, 0.01)
    r[2].should be_close(15.0, 0.01)
    r[3].should be_close(25.0, 0.01)
  end

  it "applies the pace factor and rejects bad inputs" do
    Ara6159.calculate(20.0, 5.0, 2.0, 5.0, 3)[2].should be_close(19.5, 0.01)
    expect_raises(ArgumentError) { Ara6159.calculate(-1.0, 1.0, 1.0, 1.0) }
    expect_raises(ArgumentError) { Ara6159.calculate(1.0, 1.0, 1.0, 1.0, 9) }
  end

  it "serves a trilingual page (EN default, PT, ES) with saved preference and export/import" do
    page = Ara6159::PAGE
    page.should contain(%(data-lang="pt"))
    page.should contain(%(data-lang="es"))
    page.should contain("localStorage")
    page.should contain(Ara6159::NAME_PT)
    page.should contain(Ara6159::NAME_ES)
    page.should contain(%(id="expbtn"))
    page.should contain(%(id="impfile"))
    page.should contain("does not replace a qualified professional or emergency services")
    page.should contain("Não substitui profissional habilitado nem serviços de emergência")
    page.should contain("No reemplaza a un profesional calificado ni a los servicios de emergencia")
  end

  it "is an accessibility example and ships three linked READMEs plus Pages index" do
    page = Ara6159::PAGE
    page.should contain(%(class="skip"))
    page.should contain(":focus-visible")
    page.should contain(%(aria-live="polite"))
    page.should contain("prefers-reduced-motion")
    page.should contain(%(role="img"))
    File.read("README.md").should contain("![demo](assets/demo.gif)")
    File.read("README.md").should contain("README.pt-BR.md")
    File.read("README.md").should contain("README.es.md")
    File.exists?("README.pt-BR.md").should be_true
    File.exists?("README.es.md").should be_true
    File.exists?("index.html").should be_true
  end

  it "renders a deterministic chart" do
    Ara6159.grafico_svg.should eq(Ara6159.grafico_svg)
    Ara6159.grafico_svg.should contain("<svg")
  end
end
