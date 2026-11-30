# encoding: ASCII-8BIT

require 'sinatra'
require 'coffee-script'

## I'm disabling this protection in order to allow percent-encoded slashes/dots/backslashes in paths. I don't think I am
## using paths in such a way that this would cause problems. When I dequote URI path segments, it is generally not for
## using them as file paths, but rather for transquoting them to database-safe strings, which are already very
## aggressively sanitized.
set :protection, except: :path_traversal

RootDir = File.realpath('%s/..' % __dir__)

require_relative 'string'
require_relative 'db-server-interface/core'
Database.startup

require_relative 'uri-path-segment'

## render the list of tables
get '/' do
	haml :schema
end

## create table
get '/new' do
	haml :create_table
end

post '/new' do
	name = params[:name]
	columns = Hash.new { |hash, key| hash[key] = {} }
	params.each_pair do |key, val|
		case key
		when /\Acol-([0-9]+)-name\z/
			columns[$1.to_i][:name] = val
		when /\Acol-([0-9]+)-type\z/
			columns[$1.to_i][:type] = val
		end
	end
	Database.create_table(name, columns.values)
	redirect to("/table/#{name}")
end

## read table
get '/table/:name' do |name|
	haml :read_table, locals: {name: , columns: Database.read_columns(name), rows: Database.read_rows(name)}
end

## update table
get '/table/:name/edit' do |name|
	haml :update_table, locals: {
		name: ,		origin: Database.read_columns(name)
	}
end

post '/table/:name/edit' do |name|
	delta = {}
	delta[:name] = params['table_name'] if params.has_key? 'table_name'
	delta[:columns] = Hash.new { |hash, key| hash[key] = {} }
	params.each_pair do |param, value|
		match = param.match(/\Acol(?<ord>[0-9]+)_(?<key>original_ord|name|type)\z/)
		next if match.nil?
		case match[:key]
		when 'original_ord'
			next if not value.match?(/\A[0-9]+\z/)
			value = value.to_i
		when 'type'
			value = Database::Types.keys.find { _1.to_s == value }
			next if value.nil?
		end
		delta[ :columns ][ match[:ord].to_i ][ match[:key].to_sym ] = value
	end
	## TODO: There might be a nicer way to generate this array. It feels like there should be.
	delta[:columns] = delta[:columns].keys.sort.map { delta[:columns][_1] }

	## TODO: It would probably be a good idea to do some interrogation (and possibly some cleanup) on the final `delta`
	## hash so as to prevent invalid hashes from getting passed to `Database::update_table`.
	Database.update_table(name, delta)
	redirect to('/table/%s' % name)
end

## destroy table
get '/table/:name/delete' do |name|
	haml :destroy_table, locals: {name: }
end

post '/table/:name/delete' do |name|
	if params.has_key? 'confirmed'
		Database.destroy_table(name)
		redirect to('/')
	else
		redirect to('/table/%s' % name)
	end
end

## create entry
get '/table/:name/new' do |name|
	columns = Database.read_table_columns(name)
	return 404 if not columns
	haml :create_entry, locals: {name: , columns: }
end

post '/table/:name/new' do |name|
	Database.create_row(name, params.except(:name).transform_keys {_1.delete_prefix 'entry-'} )
	redirect to('/table/%s' % name)
end

## read entry
get '/table/:name/entry/:id' do |name, id|
	haml :blank
end

## update entry
get '/table/:name/entry/:id/edit' do |name, id|
	haml :blank
end
post '/table/:name/entry/:id/edit' do |name, id|
	haml :blank
end

## destroy entry
post '/table/:name/entry/:id/delete' do |name, id|
	haml :blank
end



get '/:name.js' do |base_name|
	coffee_name = "coffeescript/#{base_name}.coffee"
	return 404 if not File.exist? coffee_name
	content_type 'text/javascript'
	js_name = "javascript/#{base_name}.js"
	return File.read(js_name) if File.exist?(js_name) and File.mtime(js_name) > File.mtime(coffee_name)
	js_code = CoffeeScript.compile File.read(coffee_name)
	File.write js_name, js_code
	js_code
end

get '/:name.css' do |base_name|
	path = "css/#{base_name}.css"
	return 404 if not File.exist? path
	content_type 'text/css'
	File.read path
end
