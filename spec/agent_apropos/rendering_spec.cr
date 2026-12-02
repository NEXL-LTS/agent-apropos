require "../spec_helper"

# A body long enough that a single document overruns the character cap on its
# own, so the summarizing branch is reached without relying on how many
# documents a caller happens to pass.
private def oversized_body : String
  "intro paragraph\n\nfiller " + ("x" * AgentApropos::Rendering::CHAR_CAP)
end

# A document whose summary is its first paragraph of `size` characters, with a
# long remainder so the full text never fits the budgets these specs pass.
private def summarizable(path : String, size : Int32) : {String, String}
  {path, ("p" * size) + "\n\n" + ("r" * 1_000)}
end

private def summary_block(path : String, size : Int32) : String
  "Convention (#{path}): #{"p" * size}\n(Read the full rule in #{path}.)"
end

private SUMMARY_HEADER = "Several conventions matched but were summarized to fit the context budget; " \
                         "read the cited files for the full text.\n\n"

describe AgentApropos::Rendering do
  describe ".context" do
    it "is empty for no documents" do
      AgentApropos::Rendering.context([] of {String, String}).should eq("")
    end

    # The cap is a context budget, so the number that matters is whether a
    # realistic convention doc still arrives whole. Nine thousand characters is
    # longer than any doc in docs/conventions/.
    it "renders a realistic convention doc in full rather than summarizing it" do
      rendered = AgentApropos::Rendering.context([{"docs/conventions/long.md", "w" * 9_000}])

      rendered.should_not contain("summarized to fit the context budget")
      rendered.should end_with("w" * 9_000)
    end

    it "labels a document with its path and keeps the body verbatim" do
      AgentApropos::Rendering.context([{"docs/conventions/specs.md", "Write the spec first."}])
        .should eq("Convention (docs/conventions/specs.md):\n\nWrite the spec first.")
    end

    it "joins several documents with the separator, labelling each with its path" do
      rendered = AgentApropos::Rendering.context([
        {"docs/conventions/a.md", "First rule."},
        {"docs/conventions/b.md", "Second rule."},
      ])

      # The separator is spelled out rather than referenced: a reader of the
      # injected context has only this rule to tell one convention from the
      # next, so what it looks like is the behaviour, not an implementation
      # detail that may follow the constant.
      rendered.should eq(
        "Convention (docs/conventions/a.md):\n\nFirst rule." \
        "\n\n---\n\n" \
        "Convention (docs/conventions/b.md):\n\nSecond rule."
      )
    end

    it "renders in full at exactly the character cap" do
      # Pad the body so the rendered document lands on the cap itself, which is
      # the last size the full branch is required to handle.
      prefix = "Convention (a.md):\n\n"
      body = "y" * (AgentApropos::Rendering::CHAR_CAP - prefix.size)

      rendered = AgentApropos::Rendering.context([{"a.md", body}])

      rendered.size.should eq(AgentApropos::Rendering::CHAR_CAP)
      rendered.should eq(prefix + body)
    end

    it "summarizes to the first paragraph and cites the path once past the cap" do
      rendered = AgentApropos::Rendering.context([{"docs/conventions/big.md", oversized_body}])

      # The whole sentence, because its second half is the actionable part: it
      # is what tells the agent the bodies were cut and where to read them.
      rendered.should start_with(
        "Several conventions matched but were summarized to fit the context budget; " \
        "read the cited files for the full text.\n\n"
      )
      rendered.should contain("Convention (docs/conventions/big.md): intro paragraph")
      rendered.should contain("(Read the full rule in docs/conventions/big.md.)")
      rendered.should_not contain("xxxx")
    end

    it "summarizes every document, still separated, once past the cap" do
      rendered = AgentApropos::Rendering.context([
        {"a.md", oversized_body},
        {"b.md", "only paragraph"},
      ])

      rendered.should contain("Convention (a.md): intro paragraph")
      rendered.should contain("Convention (b.md): only paragraph")
      rendered.should contain(AgentApropos::Rendering::SEPARATOR)
    end

    it "strips surrounding whitespace from a summarized first paragraph" do
      rendered = AgentApropos::Rendering.context([{"a.md", "  spaced heading  \n\n" + oversized_body}])

      rendered.should contain("Convention (a.md): spaced heading\n")
    end

    it "summarizes a body with no paragraph break to the whole body" do
      rendered = AgentApropos::Rendering.context([{"a.md", "single line body"}, {"b.md", oversized_body}])

      rendered.should contain("Convention (a.md): single line body\n")
    end

    it "keeps a summary of many documents within the character cap" do
      docs = (1..15).map { |i| summarizable("docs/conventions/rule#{i}.md", 1_000) }

      rendered = AgentApropos::Rendering.context(docs)

      rendered.size.should be <= AgentApropos::Rendering::CHAR_CAP
      rendered.should contain(summary_block("docs/conventions/rule1.md", 1_000))
      rendered.should end_with("docs/conventions/rule15.md")
    end

    it "summarizes every document when the summaries land exactly on the budget" do
      docs = [summarizable("a.md", 10), summarizable("b.md", 10)]
      expected = SUMMARY_HEADER + summary_block("a.md", 10) + "\n\n---\n\n" + summary_block("b.md", 10)

      AgentApropos::Rendering.context(docs, expected.size).should eq(expected)
    end

    it "lists only the paths of the documents whose summaries no longer fit" do
      docs = [summarizable("a.md", 10), summarizable("b.md", 10), summarizable("c.md", 10)]
      everything = (SUMMARY_HEADER + [summary_block("a.md", 10), summary_block("b.md", 10),
                                      summary_block("c.md", 10)].join("\n\n---\n\n")).size

      AgentApropos::Rendering.context(docs, everything - 1).should eq(
        SUMMARY_HEADER + summary_block("a.md", 10) + "\n\n---\n\n" + summary_block("b.md", 10) +
        "\n\n---\n\nMore conventions matched; read them in full: c.md"
      )
    end

    # A list of paths is the smallest form left, so it is sent even past the
    # budget rather than dropping a matched convention without a trace.
    it "still lists every path when even the list of paths is over the budget" do
      AgentApropos::Rendering.context([summarizable("a.md", 10)], 1).should eq(
        SUMMARY_HEADER + "More conventions matched; read them in full: a.md"
      )
    end

    it "lists every path when even one summary does not fit" do
      docs = [summarizable("a.md", 5_000), summarizable("b.md", 10)]

      AgentApropos::Rendering.context(docs, 200).should eq(
        SUMMARY_HEADER + "More conventions matched; read them in full: a.md, b.md"
      )
    end

    # Each count of kept summaries, from none to all, is chosen at exactly its
    # rendered size and not one character below it, so the size the selection
    # measures cannot drift from the text it then renders.
    it "keeps each number of summaries at exactly its rendered size" do
      docs = [summarizable("a.md", 10), summarizable("bb.md", 20), summarizable("ccc.md", 30)]
      blocks = [summary_block("a.md", 10), summary_block("bb.md", 20), summary_block("ccc.md", 30)]
      paths = ["a.md", "bb.md", "ccc.md"]

      (0..3).each do |kept|
        parts = blocks.first(kept)
        parts << "More conventions matched; read them in full: #{paths[kept..].join(", ")}" if kept < 3
        expected = SUMMARY_HEADER + parts.join("\n\n---\n\n")

        AgentApropos::Rendering.context(docs, expected.size).should eq(expected)
        AgentApropos::Rendering.context(docs, expected.size - 1).should_not eq(expected) if kept > 0
      end
    end
  end
end
