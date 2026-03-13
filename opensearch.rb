#!/usr/bin/env ruby

require 'faraday'
require 'json'
require "time"

def connection
  conn ||= Faraday.new('https://opensearch-01.patron.local', ssl: {verify: false}) do |conn|
    conn.request(:authorization, :basic, 'admin', '4U5Q7WQncmjEBkpcE3iy')
  end
end

def document(id)
  url = '/logs-rizur-*'
  response = connection.get("/logs-rizur-passport-2026.03.11/_doc/#{id}")
  puts(response.body)
end

start_time = Time.parse("2026-03-11 00:00:00").getutc.iso8601
end_time = Time.parse("2026-03-11 00:05:00").getutc.iso8601

query = {
  "size": 1000,
  "sort": [ { "@timestamp": { "order": "asc" }}],
  "query": {
    "bool": {
      "filter": [
        { "term": { "application": "rizur.passport"}},
        { "range": { "@timestamp": { "gte": start_time, "lte": end_time }}}
      ]
    }
  }
}

puts(start_time)
puts(end_time)

response = connection.post('/logs-rizur-*/_search', query.to_json, "Content-type": "application/json")
data = JSON.parse(response.body, symbolize_names: false)

data['hits']['hits'].each do |hit|
  s = hit['_source']
  # puts JSON.pretty_generate hit
  puts("#{s['@timestamp']},#{s['MessageType']},#{s['StoreLocationID']},#{s['application']}")
  puts s['xml']
end

puts data['hits']['hits'].size

# 3566-01-1798^327537^