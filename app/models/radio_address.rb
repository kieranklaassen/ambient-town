# The radio's own address: the site's host name with "radio." before it, as
# radio.ambient.town is to ambient.town. At that address the radio is the front page
# (config/routes.rb, RadiosController), and the rest of the site is not: every other address
# there is sent to the same address at the site's own host, so the site is never found a
# second time under the radio's name, and nobody signs in there.
#
# No setting names the address. A host is the radio's when its name begins with "radio." and
# the rest of the name is one of the site's own host names (APP_HOSTS, which Kamal fills
# from the proxy's hosts: config/deploy.yml). So a site whose only name happens to begin
# with "radio." is the whole site, as it was. Where APP_HOSTS is not set, in development and
# in the tests, any host that begins with "radio." is the radio's: radio.localhost is.
module RadioAddress
  LABEL = "radio."
  # What the radio's page asks for where it stands, which is answered there as it is at the
  # site's own host: its list, the audio and the covers of the pieces it plays, the file of
  # a playable piece it plays live, and the health check. The audio has to come from the
  # page's own address: a browser hands sound from another one to the page's mix as silence.
  # The picture its head names for a link's preview is answered there too.
  OWN = %r{\A/(?:radio/pieces|square/[a-z0-9-]+/(?:audio|piece|cover|cover-small)|welcome\.jpg|up)\z}

  class << self
    # As a route constraint: the request came to the radio's address.
    def matches?(request)
      host = request.host
      host.start_with?(LABEL) && site?(host.delete_prefix(LABEL))
    end

    # The request came to the radio's address for something that is not the radio's: an
    # address of the rest of the site, which is at the site's own host.
    def elsewhere?(request)
      matches?(request) && !OWN.match?(request.path)
    end

    # The site's own address, for a request that came to the radio's: the same scheme and
    # port, and the host without "radio." before it.
    def site(request)
      "#{request.protocol}#{request.host.delete_prefix(LABEL)}#{request.port_string}"
    end

    private
      def site?(host)
        hosts = ENV.fetch("APP_HOSTS", "").split(",").map(&:strip).reject(&:empty?)
        hosts.empty? || hosts.include?(host)
      end
  end
end
