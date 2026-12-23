#!/usr/bin/env ruby
# register.rb - forthgraph: append-only, hash-chained register writer and
# verifier. INSTRUMENT, not product code (the Dec 23 ruling): the chain is
# computed in the Mac's standing Ruby toolchain so the product stays pure
# pForth. Contract ported decision-by-decision from rubygraph bin/register.rb
# (read from the source, Dec 23 2026); type set gains "probe" and "note" for
# the KU probe protocol.
# DRAFT v1, NOT RUN. Corrections are NEW ENTRIES, never edits.

require "digest"
require "json"
require "time"
require "fileutils"

def last_hash(path)
  return "GENESIS" unless File.exist?(path)
  File.foreach(path).map { |l| JSON.parse(l).fetch("hash") }.last
end

def register_append(path, type, payload)
  FileUtils.mkdir_p(File.dirname(path))   # bootstrap the register dir (corrections #5)
  entry = {
    "ts" => Time.now.utc.iso8601,
    "type" => type,   # "prereg" | "run" | "verdict" | "correction" | "probe" | "note"
    "payload" => payload,
  }
  entry["prev"] = last_hash(path)
  entry["hash"] = Digest::SHA256.hexdigest(JSON.generate(entry))
  File.open(path, "a") { |f| f.puts JSON.generate(entry) }
  entry["hash"]
end

def register_verify(path)
  return [false, 0, "absent"] unless File.exist?(path)
  prev = "GENESIS"
  n = 0
  File.foreach(path) do |line|
    e = JSON.parse(line)
    recomputed = e.delete("hash")
    return [false, n, "hash mismatch"] unless
      Digest::SHA256.hexdigest(JSON.generate(e)) == recomputed
    return [false, n, "chain break"] unless e["prev"] == prev
    prev = recomputed
    n += 1
  end
  [true, n, "ok"]
end

if $PROGRAM_NAME == __FILE__
  path = ENV.fetch("FORTHGRAPH_REGISTER",
                   File.join("register", "forthgraph.jsonl"))
  case ARGV[0]
  when "verify" then puts "register verify: #{register_verify(path).inspect}"
  when "append" then puts register_append(path, ARGV[1], JSON.parse(ARGV[2]))
  else abort "usage: register.rb verify | append <type> <json-payload>"
  end
end
