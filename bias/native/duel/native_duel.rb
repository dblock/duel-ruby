# frozen_string_literal: true

# Both versions run the same machine code, each worker from a copy of
# its own of the extension: identical code that must compare even.

setup do
  raw = JSON.generate({"class" => "Job", "args" => [1, "two"], "jid" => "0" * 24, "queue" => "default"})
  @reply = "*2\r\n$7\r\ndefault\r\n$#{raw.bytesize}\r\n#{raw}\r\n"
  @data = "x" * 4096
end

duel "native: parse a reply" do
  BiasNative.parse(@reply)
end

duel "native: checksum 4 KB" do
  BiasNative.checksum(@data)
end
