#!perl -T

use strict;
use warnings;
use Test::More;

if ( $ENV{RELEASE_TESTING} ) {
    plan tests => 45;
}
else {
    plan( skip_all => "Basic usage tests not required for installation" );
}

use_ok('Geo::IPinfoMax');

my $ip;

$ip = Geo::IPinfoMax->new( token => $ENV{IPINFO_TOKEN} );
isa_ok( $ip, "Geo::IPinfoMax", '$ip' );

ok($ip->info(), "info() works with no IP");

ok( $ip->info("8.8.8.8"), "info() return an object when querying a valid IP" );

is( $ip->info("1000.1000.1.1"),
    undef, "info() return undef when querying an invalid IP" );

# Test 8.8.8.8
my $details = $ip->info( '8.8.8.8' );
ok( $details, "Got details for 8.8.8.8" );
is( $details->ip, "8.8.8.8", "IP field is correct" );
is( $details->hostname, "dns.google", "Hostname is correct" );

# Test geo fields
ok( $details->geo, "geo object exists" );
is( $details->geo->city, "Mountain View", "City is correct" );
is( $details->geo->region, "California", "Region is correct" );
is( $details->geo->region_code, "CA", "Region code is correct" );
is( $details->geo->country, "United States", "Country is correct" );
is( $details->geo->country_code, "US", "Country code is correct" );
is( $details->geo->continent, "North America", "Continent is correct" );
is( $details->geo->continent_code, "NA", "Continent code is correct" );
ok( defined $details->geo->latitude, "Latitude is defined" );
ok( defined $details->geo->longitude, "Longitude is defined" );
is( $details->geo->timezone, "America/Los_Angeles", "Timezone is correct" );
is( $details->geo->postal_code, "94043", "Postal code is correct" );

# Test AS fields
ok( $details->as, "as object exists" );
is( $details->as->asn, "AS15169", "ASN is correct" );
is( $details->as->name, "Google LLC", "AS name is correct" );
is( $details->as->domain, "google.com", "AS domain is correct" );
is( $details->as->type, "hosting", "AS type is correct" );

# Test network flags
ok( defined $details->is_anonymous, "is_anonymous is defined" );
ok( defined $details->is_anycast, "is_anycast is defined" );
ok( defined $details->is_hosting, "is_hosting is defined" );
ok( defined $details->is_mobile, "is_mobile is defined" );
ok( defined $details->is_satellite, "is_satellite is defined" );

# Test anonymous object
ok( $details->anonymous, "anonymous object exists" );
ok( defined $details->anonymous->is_proxy, "anonymous is_proxy is defined" );
ok( defined $details->anonymous->is_relay, "anonymous is_relay is defined" );
ok( defined $details->anonymous->is_tor, "anonymous is_tor is defined" );
ok( defined $details->anonymous->is_vpn, "anonymous is_vpn is defined" );

# Test residential proxy fields on an IP that is not a residential proxy
ok( defined $details->anonymous->is_res_proxy, "anonymous is_res_proxy is defined" );
ok( !$details->anonymous->is_res_proxy, "8.8.8.8 is not a residential proxy" );
is( $details->anonymous->last_seen, undef, "last_seen is undef" );
is( $details->anonymous->percent_days_seen, undef, "percent_days_seen is undef" );

# Test mobile object
ok( defined $details->mobile, "mobile object is defined" );

# Test residential proxy fields. Residential proxy data changes over time,
# so check them on a fixed response instead of a live lookup.
my $res_proxy = Geo::DetailsMax->new( {
    ip        => '102.214.45.113',
    anonymous => {
        name              => 'ProxyScrape',
        is_res_proxy      => 1,
        last_seen         => '2026-08-21',
        percent_days_seen => 100,
    },
} );
ok( $res_proxy->anonymous->is_res_proxy, "is_res_proxy is true" );
is( $res_proxy->anonymous->name, "ProxyScrape", "anonymous name is correct" );
is( $res_proxy->anonymous->last_seen, "2026-08-21", "last_seen is correct" );
is( $res_proxy->anonymous->percent_days_seen, 100, "percent_days_seen is correct" );

# Test bogon
my $bogon_details = $ip->info( '127.0.0.1' );
ok( $bogon_details->bogon, "Bogon IP detected" );
