# The switch that hands the Mac app to anyone while the rest of the site is in early access
# (MAC_APP_FOR_ANYONE, config/application.rb). With it on, the download page, the disk image
# and the update archive ask for no code, and the landing page says where the app is. It
# opens nothing on a site that is its owner's alone: there the sign-in stands in front of
# the app as it does in front of everything else.
module MacAppForAnyone
  extend ActiveSupport::Concern

  private
    def mac_app_for_anyone?
      Rails.configuration.x.mac_app_for_anyone.present? && !owner_only?
    end

    # Whether whoever asks is someone the app is handed to: anyone at all with the switch on,
    # and otherwise whoever is past early access.
    def may_have_mac_app?
      mac_app_for_anyone? || early_access?
    end
end
