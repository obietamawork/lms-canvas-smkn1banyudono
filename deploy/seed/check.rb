# frozen_string_literal: true

# Tiny assertion helper for the *_verify.rb scripts: prints PASS/FAIL per
# check and exits 1 if any failed.
module Check
  @failures = 0

  def self.that(description, ok, detail = nil)
    puts "#{ok ? "PASS" : "FAIL"}  #{description}#{detail && !ok ? "  (got: #{detail.inspect})" : ""}"
    @failures += 1 unless ok
  end

  def self.finish
    puts(@failures.zero? ? "ALL CHECKS PASSED" : "#{@failures} CHECK(S) FAILED")
    exit(@failures.zero? ? 0 : 1)
  end
end
