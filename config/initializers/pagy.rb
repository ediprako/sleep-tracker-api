# Pagy initializer file (8.8.7)
# Customize only what you really need and notice that the core Pagy works also without any of the following lines.
# Should you just cherry pick part of this file, please maintain the require-order and the formal structure.
# Docs: https://ddnexus.github.io/pagy/docs/how-to

# Core variables (optional but useful to customize)
# https://ddnexus.github.io/pagy/docs/api/pagy#variables
Pagy::DEFAULT[:limit] = 20        # items per page
Pagy::DEFAULT[:size]  = 9         # nav bar links
# Pagy::DEFAULT[:page_param] = :page    # page param name
# Pagy::DEFAULT[:params] = {}           # extra params for :params method
# Pagy::DEFAULT[:fragment] = '#fragment' # extra fragment for :params method
# Pagy::DEFAULT[:link_extra] = 'data-remote="true"' # extra attributes for links
# Pagy::DEFAULT[:i18n_key] = 'pagy.item_name'       # i18n key
# Pagy::DEFAULT[:cycle] = true                      # when enabled <nav> links: :prev_url, :next_url, :last_url become :first_url

# Extras
# See https://ddnexus.github.io/pagy/categories/extra

# Backend Extras

# Array extra: Paginate arrays efficiently, avoiding expensive array-wrapping and without overriding
# https://ddnexus.github.io/pagy/docs/extras/array
# require 'pagy/extras/array'

# Calendar extra: Add pagination filtering by calendar time unit (year, quarter, month, week, day)
# https://ddnexus.github.io/pagy/docs/extras/calendar
# require 'pagy/extras/calendar'

# Countless extra: Paginate without any count, saving one query per rendering
# https://ddnexus.github.io/pagy/docs/extras/countless
# require 'pagy/extras/countless'

# Elasticsearch Rails extra: Paginate `ElasticsearchRails::Results` objects
# https://ddnexus.github.io/pagy/docs/extras/elasticsearch_rails
# require 'pagy/extras/elasticsearch_rails'

# Headers extra: http response headers (and other helpers) useful for API pagination
# https://ddnexus.github.io/pagy/docs/extras/headers
require "pagy/extras/headers"

# Keyset extra: Paginate with the fastest and most efficient pagination algorithm
# https://ddnexus.github.io/pagy/docs/extras/keyset
# require 'pagy/extras/keyset'

# Limit extra: Allow the client to request a custom number of items per page with an optional limit
# https://ddnexus.github.io/pagy/docs/extras/limit
# require 'pagy/extras/limit'

# Metadata extra: Provides the pagination metadata to Javascript frameworks like Vue.js, react.js, etc.
# https://ddnexus.github.io/pagy/docs/extras/metadata
require "pagy/extras/metadata"

# Searchkick extra: Paginate `Searchkick::Results` objects
# https://ddnexus.github.io/pagy/docs/extras/searchkick
# require 'pagy/extras/searchkick'

# Frontend Extras

# Bootstrap extra: Add nav, nav_js and combo_nav_js helpers and templates for Bootstrap pagination
# https://ddnexus.github.io/pagy/docs/extras/bootstrap
# require 'pagy/extras/bootstrap'

# Bulma extra: Add nav, nav_js and combo_nav_js helpers and templates for Bulma pagination
# https://ddnexus.github.io/pagy/docs/extras/bulma
# require 'pagy/extras/bulma'

# Foundation extra: Add nav, nav_js and combo_nav_js helpers and templates for Foundation pagination
# https://ddnexus.github.io/pagy/docs/extras/foundation
# require 'pagy/extras/foundation'

# Materialize extra: Add nav, nav_js and combo_nav_js helpers and templates for Materialize pagination
# https://ddnexus.github.io/pagy/docs/extras/materialize
# require 'pagy/extras/materialize'

# Navs extra: Add nav_js and combo_nav_js javascript helpers
# https://ddnexus.github.io/pagy/docs/extras/navs
# require 'pagy/extras/navs'

# Semantic extra: Add nav, nav_js and combo_nav_js helpers for Semantic UI pagination
# https://ddnexus.github.io/pagy/docs/extras/semantic
# require 'pagy/extras/semantic'

# UIkit extra: Add nav helper and templates for UIkit pagination
# https://ddnexus.github.io/pagy/docs/extras/uikit
# require 'pagy/extras/uikit'

# Feature Extras

# Gearbox extra: Automatically change the number of items per page depending on the page number
# https://ddnexus.github.io/pagy/docs/extras/gearbox
# require 'pagy/extras/gearbox'

# Items extra: Allow the client to request a custom number of items per page with an optional selector UI
# https://ddnexus.github.io/pagy/docs/extras/items
# require 'pagy/extras/items'

# Overflow extra: Allow for easy handling of overflowing pages
# https://ddnexus.github.io/pagy/docs/extras/overflow
require "pagy/extras/overflow"
Pagy::DEFAULT[:overflow] = :last_page

# Trim extra: Remove the page=1 param from links
# https://ddnexus.github.io/pagy/docs/extras/trim
# require 'pagy/extras/trim'
