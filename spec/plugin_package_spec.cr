require "spec"
require "json"
require "yaml"
require "../src/agent_apropos/version"

# The skills plugin under plugins/agent-apropos/ ships to agents through two
# manifest formats: .claude-plugin/ (read by Claude Code and Copilot CLI) and
# .codex-plugin/ (Codex). Nothing in those agents checks that the two agree with
# each other or with the binary, so this spec does.
module PluginPackageSpec
  ROOT        = Path[__DIR__].parent
  PLUGIN_NAME = "agent-apropos"
  PLUGIN_DIR  = ROOT / "plugins" / PLUGIN_NAME
  SKILLS_DIR  = PLUGIN_DIR / "skills"
  SKILLS      = %w[
    bootstrapping-conventions
    capturing-a-learning
    graduating-conventions
    reviewing-conventions
    writing-a-convention
  ]

  def self.json(*parts : String) : JSON::Any
    JSON.parse(File.read(ROOT.join(*parts)))
  end

  def self.skill_frontmatter(name : String) : YAML::Any
    text = File.read(SKILLS_DIR / name / "SKILL.md")
    text.starts_with?("---\n").should be_true
    YAML.parse(text.split("---\n", 3)[1])
  end
end

describe "the agent-apropos skills plugin" do
  {
    {".claude-plugin", "plugin.json"},
    {".codex-plugin", "plugin.json"},
  }.each do |dir, file|
    it "#{dir}/#{file} names the plugin and pins the binary's version" do
      manifest = PluginPackageSpec.json("plugins", PluginPackageSpec::PLUGIN_NAME, dir, file)
      manifest["name"].as_s.should eq(PluginPackageSpec::PLUGIN_NAME)
      manifest["version"].as_s.should eq(AgentApropos::VERSION)
      manifest["description"].as_s.should_not be_empty
    end
  end

  it "is listed in the Claude Code / Copilot marketplace" do
    plugins = PluginPackageSpec.json(".claude-plugin", "marketplace.json")["plugins"].as_a
    entry = plugins.find! { |plugin| plugin["name"].as_s == PluginPackageSpec::PLUGIN_NAME }
    entry["source"].as_s.should eq("./plugins/#{PluginPackageSpec::PLUGIN_NAME}")
  end

  it "is listed in the Codex marketplace" do
    plugins = PluginPackageSpec.json(".agents", "plugins", "marketplace.json")["plugins"].as_a
    entry = plugins.find! { |plugin| plugin["name"].as_s == PluginPackageSpec::PLUGIN_NAME }
    entry["source"]["path"].as_s.should eq("./plugins/#{PluginPackageSpec::PLUGIN_NAME}")
  end

  it "ships exactly the expected skills" do
    shipped = Dir.children(PluginPackageSpec::SKILLS_DIR).sort
    shipped.should eq(PluginPackageSpec::SKILLS)
  end

  PluginPackageSpec::SKILLS.each do |skill|
    it "#{skill}/SKILL.md names its own directory and describes when to use it" do
      frontmatter = PluginPackageSpec.skill_frontmatter(skill)
      frontmatter["name"].as_s.should eq(skill)
      frontmatter["description"].as_s.should start_with("Use when")
    end
  end
end
