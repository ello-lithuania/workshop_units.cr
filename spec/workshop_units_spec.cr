require "./spec_helper"

describe WorkshopUnits do
  it "converts tool units" do
    WorkshopUnits.convert(1, "lbf.ft", "Nm").should be_close(1.3558179483, 1e-9)
    WorkshopUnits.convert(1, "bar", "psi").should be_close(14.503773773, 1e-8)
    WorkshopUnits.convert(1, "cfm", "l/min").should be_close(28.316846592, 1e-9)
    WorkshopUnits.convert(1, "hp", "W").should be_close(745.69987158, 1e-7)
    WorkshopUnits.convert(1, "PS", "W").should be_close(735.49875, 1e-9)
    WorkshopUnits.convert(80, "ft-lb", "Nm").round(2).should eq(108.47)
  end

  it "finds the nearest inch fraction" do
    fraction = WorkshopUnits.nearest_fraction(13)
    fraction.text.should eq("33/64")
    fraction.difference_mm.should be_close(0.096875, 1e-9)
    WorkshopUnits.nearest_fraction(38.1).text.should eq("1 1/2")
    WorkshopUnits.nearest_fraction(25.4).text.should eq("1")
    WorkshopUnits.nearest_fraction(0).text.should eq("0")
    WorkshopUnits.nearest_fraction(10, 16).text.should eq("3/8")
  end

  it "has a known unit behind every alias" do
    WorkshopUnits::ALIASES.each_value do |unit|
      WorkshopUnits.convert(1, unit, unit).should be_close(1, 1e-12)
    end
  end

  it "refuses what cannot be converted" do
    expect_raises(WorkshopUnits::Error) { WorkshopUnits.convert(1, "Nm", "bar") }
    expect_raises(WorkshopUnits::Error) { WorkshopUnits.convert(1, "furlong", "m") }
    expect_raises(WorkshopUnits::Error) { WorkshopUnits.convert(Float64::NAN, "m", "mm") }
    expect_raises(WorkshopUnits::Error) { WorkshopUnits.nearest_fraction(-1) }
    expect_raises(WorkshopUnits::Error) { WorkshopUnits.nearest_fraction(1, 0) }
  end
end
