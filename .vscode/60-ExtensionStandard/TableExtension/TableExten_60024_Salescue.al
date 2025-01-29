tableextension 60024 "NXT Sales Cue" extends "Sales Cue"
{
    fields
    {
        // Add changes to table fields here
         //Customize BW.WW LEK Wannarat 19-12-2024 
        field(60000; "NXT Assembly Order"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Assembly Header" where("Document Type" = filter(Order),
                                                        "NXT Production Type" = filter(Assembly)));
        }
        field(60001; "NXT Tumbling Order"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Assembly Header" where("Document Type" = filter(Order),
                                                        "NXT Production Type" = filter(Tumbling)));
        }
        field(60002; "NXT Pork Cha-Shu Order"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Assembly Header" where("Document Type" = filter(Order),
                                                        "NXT Production Type" = filter("Pork Cha-Shu")));
        }
        field(60003; "NXT Sauce and Soup Order"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Assembly Header" where("Document Type" = filter(Order),
                                                        "NXT Production Type" = filter("Sauce and Soup")));
        }
        field(60004; "NXT Posted Assembly Order"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Posted Assembly Header" where("NXT Production Type" = filter(Assembly)));
        }
        field(60005; "NXT Posted Tumbling Order"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Posted Assembly Header" where("NXT Production Type" = filter(Tumbling)));
        }
        field(60006; "NXT Posted Pork Cha-Shu Order"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Posted Assembly Header" where("NXT Production Type" = filter("Pork Cha-Shu")));
        }
        field(60007; "NXT Posted Sauce and Soup Order"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Posted Assembly Header" where("NXT Production Type" = filter("Sauce and Soup")));
        }
        field(60008; "NXT Dissect Order"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("NXT Dissect Order Header" where(Status = filter(<> Posted)));
        }
        field(60009; "NXT Posted Dissect Order"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("NXT Dissect Order Header" where(Status = filter(Posted)));
        }
        field(60010; "NXT Transfer Order"; Integer)
        {
            CalcFormula = Count("Transfer Header");
            FieldClass = FlowField;
        }

        field(60011; "NXT Transfer Shipment"; Integer)
        {
            CalcFormula = Count("Transfer Shipment Header");
            FieldClass = FlowField;
        }

        field(60012; "NXT Transfer Receipt"; Integer)
        {
            CalcFormula = Count("Transfer Receipt Header");
            FieldClass = FlowField;
        }
        field(60013; "NXT Sales Order Shipment"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Sales Header" where("Document Type" = const(Order),    
                                                    "Completely Shipped" = const(false),
                                                    "NXT Complete Update Qty Ship" = const(true)));
        }
         //Customize BW.WW LEK Wannarat 19-12-2024 
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;
}