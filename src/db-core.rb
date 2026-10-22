# encoding: ASCII-8BIT

require 'sqlite3'

require_relative 'quoting-scheme'

module Database

	Types = {
		bool: -'Boolean', color: -'Color', int: -'Integer', real: -'Real Number', string: -'Text',
		date: -'Date', time: -'Time', datetime: -'Date & Time',
		email: -'Email', phone: -'Phone Number', url: -'URL', money: -'Money',
		file: -'File'
	}.freeze

	require_relative 'db-proxy'
	require_relative 'db-server-interface'

	def self.init
		Proxy.init
	end
end
