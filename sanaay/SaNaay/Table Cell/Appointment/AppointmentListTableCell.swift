//
//  AppointmentListTableCell.swift
//  SaNaaY_D
//
//  Created by DEEPAK JAIN on 08/10/24.
//

import UIKit

class AppointmentListTableCell: UITableViewCell {

    @IBOutlet weak var view_Base: UIView!
    @IBOutlet weak var lbl_Name: UILabel!
    @IBOutlet weak var lbl_Time: UILabel!
    @IBOutlet weak var lbl_Date: UILabel!
    @IBOutlet weak var view_TimeBG: UIView!
    @IBOutlet weak var view_DateBG: UIView!
    
    @IBOutlet weak var view_ButtonBG: UIView!
    @IBOutlet weak var btn_viewReport: UIControl!
    @IBOutlet weak var btn_Reschedule: UIControl!
    @IBOutlet weak var constraint_view_ButtonBG_Top: NSLayoutConstraint!
    @IBOutlet weak var constraint_view_ButtonBG_Height: NSLayoutConstraint!
    
    var didTappedonViewReport: ((UIControl)->Void)? = nil
    var didTappedonReschedule: ((UIControl)->Void)? = nil
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    @IBAction func btn_report_Action(_ sender: UIControl) {
        self.didTappedonViewReport?(sender)
    }
    
    
    @IBAction func btn_reschedule_Action(_ sender: UIControl) {
        self.didTappedonReschedule?(sender)
    }
    
    
    
}
