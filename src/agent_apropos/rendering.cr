module AgentApropos
  module Rendering
    extend self

    CHAR_CAP = 10_000

    SEPARATOR = "\n\n---\n\n"

    def context(docs : Array({String, String}), budget : Int32 = CHAR_CAP) : String
      full = docs.map { |(path, body)| "Convention (#{path}):\n\n#{body}" }.join(SEPARATOR)
      full.size <= budget ? full : summarized(docs, budget)
    end

    SUMMARY_HEADER = "Several conventions matched but were summarized to fit the context budget; " \
                     "read the cited files for the full text.\n\n"

    private def summarized(docs : Array({String, String}), budget : Int32) : String
      blocks = docs.map do |(path, body)|
        "Convention (#{path}): #{first_paragraph(body)}\n(Read the full rule in #{path}.)"
      end
      paths = docs.map(&.first)
      kept = docs.size
      while kept > 0 && summary(blocks, paths, kept).size > budget
        kept -= 1
      end
      summary(blocks, paths, kept)
    end

    private def summary(blocks : Array(String), paths : Array(String), kept : Int32) : String
      parts = blocks.first(kept)
      rest = paths[kept..]
      parts << "More conventions matched; read them in full: #{rest.join(", ")}" unless rest.empty?
      SUMMARY_HEADER + parts.join(SEPARATOR)
    end

    private def first_paragraph(body : String) : String
      body.split("\n\n", 2).first.strip
    end
  end
end
