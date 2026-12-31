# workshop_units

Converts torque, pressure, air flow, power, mass and length, and finds the nearest inch fraction. A small Crystal shard without dependencies.

## Installation

Add this to your `shard.yml` and run `shards install`:

```yaml
dependencies:
  workshop_units:
    github: ello-lithuania/workshop_units.cr
```

## Usage

```crystal
require "workshop_units"

WorkshopUnits.convert(80, "ft-lb", "Nm").round(2) # => 108.47
WorkshopUnits.convert(8, "bar", "psi").round(2)   # => 116.03

fraction = WorkshopUnits.nearest_fraction(13)
fraction.text                    # => "33/64"
fraction.difference_mm.round(3) # => 0.097
```

Mixing units of different kinds, such as torque and pressure, raises
`WorkshopUnits::Error`. The nearest fraction is not always a safe substitute: a spanner
that is nearly the right size can still round off a bolt, so check `difference_mm`.

## Development

Run the tests with `crystal spec`.

## About

Made by [Dirbtuvems](https://dirbtuvems.lt/), a Lithuanian shop for workshop tools. MIT licence.
