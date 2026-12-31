# Converts the units found on tools: torque, pressure, air flow, power, mass
# and length. Also finds the inch fraction nearest to a metric size.
module WorkshopUnits
  extend self

  VERSION = "1.0.0"

  # Raised for unknown units and for units of different kinds.
  class Error < ArgumentError
  end

  private INCH =     0.0254
  private LB   = 0.45359237
  private G    =    9.80665
  private LBF  = LB * G
  private FOOT = 12 * INCH

  # Every unit, grouped by kind, with its factor to the base unit.
  UNITS = {
    "torque" => {
      "nm" => 1.0, "kgf.m" => G, "kgf.cm" => G / 100,
      "lbf.ft" => LBF * FOOT, "lbf.in" => LBF * INCH,
    },
    "pressure" => {
      "pa" => 1.0, "kpa" => 1e3, "mpa" => 1e6, "bar" => 1e5,
      "psi" => LBF / (INCH * INCH), "atm" => 101325.0, "at" => G * 1e4,
    },
    "flow" => {
      "l/min" => 1.0, "l/s" => 60.0, "m3/h" => 1000.0 / 60,
      "cfm" => FOOT * FOOT * FOOT * 1000,
    },
    "power" => {
      "w" => 1.0, "kw" => 1e3, "ps" => 75 * G, "hp" => 550 * LBF * FOOT,
    },
    "mass" => {
      "kg" => 1.0, "g" => 1e-3, "t" => 1e3,
      "lb" => LB, "oz" => LB / 16, "short-ton" => 2000 * LB,
    },
    "length" => {
      "m" => 1.0, "cm" => 1e-2, "mm" => 1e-3, "in" => INCH, "ft" => FOOT,
    },
  }

  # Other spellings that `convert` understands.
  ALIASES = {
    "n.m" => "nm", "n-m" => "nm",
    "kgm" => "kgf.m", "kg.m" => "kgf.m", "kgcm" => "kgf.cm", "kg.cm" => "kgf.cm",
    "ftlb" => "lbf.ft", "ft-lb" => "lbf.ft", "ft.lb" => "lbf.ft",
    "lb-ft" => "lbf.ft", "lb.ft" => "lbf.ft", "lbft" => "lbf.ft",
    "inlb" => "lbf.in", "in-lb" => "lbf.in", "in.lb" => "lbf.in", "lb-in" => "lbf.in",
    "lpm" => "l/min", "lps" => "l/s", "m3h" => "m3/h", "ft3/min" => "cfm",
    "inch" => "in", "\"" => "in", "lbs" => "lb",
  }

  # An inch fraction and how far it is from the size asked for, in
  # millimetres. A positive difference means that the fraction is larger.
  record Fraction, text : String, difference_mm : Float64

  # Converts *value* between two units of the same kind. Case is ignored.
  #
  # ```
  # WorkshopUnits.convert(80, "ft-lb", "Nm").round(2) # => 108.47
  # WorkshopUnits.convert(8, "bar", "psi").round(2)   # => 116.03
  # ```
  def convert(value : Number, from : String, to : String) : Float64
    number = value.to_f64
    raise Error.new("the value must be a finite number") unless number.finite?
    from_kind, from_factor = find(from)
    to_kind, to_factor = find(to)
    raise Error.new("cannot convert #{from_kind} to #{to_kind}") unless from_kind == to_kind
    number * from_factor / to_factor
  end

  # The inch fraction nearest to a size in millimetres.
  #
  # ```
  # WorkshopUnits.nearest_fraction(13).text     # => "33/64"
  # WorkshopUnits.nearest_fraction(10, 16).text # => "3/8"
  # ```
  def nearest_fraction(mm : Number, denominator : Int = 64) : Fraction
    size = mm.to_f64
    raise Error.new("the size must be zero or more") unless size.finite? && size >= 0
    raise Error.new("the denominator must be at least 1") if denominator < 1

    steps = (size / 25.4 * denominator).round.to_i64
    whole, rest = steps.divmod(denominator.to_i64)
    Fraction.new(fraction_text(whole, rest, denominator.to_i64), steps * 25.4 / denominator - size)
  end

  private def fraction_text(whole : Int64, rest : Int64, denominator : Int64) : String
    return whole.to_s if rest == 0
    divisor = rest.gcd(denominator)
    fraction = "#{rest // divisor}/#{denominator // divisor}"
    whole == 0 ? fraction : "#{whole} #{fraction}"
  end

  private def find(unit : String) : {String, Float64}
    key = unit.strip.downcase
    key = ALIASES.fetch(key, key)
    UNITS.each do |kind, factors|
      if factor = factors[key]?
        return {kind, factor}
      end
    end
    raise Error.new("unknown unit: #{unit}")
  end
end
