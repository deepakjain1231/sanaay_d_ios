//
//  SelectVikritiTest.swift
//  SaNaaY_D
//
//  Created by DEEPAK JAIN on 08/10/24.
//

import UIKit

class SelectVikritiTest: UIViewController, delegate_Pulse_DoneAction {
    
    var is_new_Patient = false
    var is_showingSaNaaYOnly = false
    var is_selelction = ScreenType.naadi_by_doctor
    @IBOutlet weak var lbl_navHeader: UILabel!
    @IBOutlet weak var lbl_title: UILabel!
    @IBOutlet weak var lbl_patient_prakriti: UILabel!
    @IBOutlet weak var view_prakritiBG: UIView!
    @IBOutlet weak var lbl_naadi_by_doctor: UILabel!
    @IBOutlet weak var lbl_naadi_by_sanaay: UILabel!
    @IBOutlet weak var btn_naadi_by_doctor: UIControl!
    @IBOutlet weak var btn_naadi_by_sanaay: UIControl!
    @IBOutlet weak var btn_continue: UIControl!
    @IBOutlet weak var img_naadi_by_doctor: UIImageView!
    @IBOutlet weak var img_naadi_by_sanaay: UIImageView!
    @IBOutlet weak var constraint_naadi_by_doctor_Top: NSLayoutConstraint!
    @IBOutlet weak var constraint_naadi_by_doctor_Height: NSLayoutConstraint!
    @IBOutlet weak var constraint_view_titleBG_Height: NSLayoutConstraint!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.setupAttributeText()
        
        if self.is_showingSaNaaYOnly {
            self.lbl_title.text = ""
            self.btn_naadi_by_doctor.isHidden = true
            self.constraint_naadi_by_doctor_Top.constant = -22
            self.constraint_naadi_by_doctor_Height.constant = 0
            self.is_selelction = ScreenType.naadi_by_sanaay
            self.img_naadi_by_sanaay.image = UIImage.init(named: "icon_selected")
            self.img_naadi_by_doctor.image = UIImage.init(named: "icon_unselected")
        }

    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if self.is_showingSaNaaYOnly {
            self.perform(#selector(self.gotoPulseAssessmentInstruction), with: nil, afterDelay: 1.0)
        }
    }
    
    func setupAttributeText() {
        let str_prakriti = appDelegate.dic_patient_response?.prakriti ?? ""
        let str_Text = "Patient's Prakriti is \(appDelegate.dic_patient_response?.prakriti ?? "")"

        let newText = NSMutableAttributedString.init(string: str_Text)
        newText.addAttribute(NSAttributedString.Key.font, value: UIFont.AppFontMedium(15), range: NSRange.init(location: 0, length: newText.length))
        newText.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.black, range: NSRange.init(location: 0, length: newText.length))
        
        let textRange = NSString(string: str_Text)

        let highlight_range = textRange.range(of: str_prakriti)
        
        newText.addAttribute(NSAttributedString.Key.font, value: UIFont.AppFontBold(15), range: highlight_range)
        newText.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.black, range: highlight_range)
        self.lbl_patient_prakriti.attributedText = newText
        
        if str_prakriti == "" {
            self.view_prakritiBG.isHidden = true
            self.constraint_view_titleBG_Height.constant = 0
        }
    }
    
    func done_naadi_by_doctor() {
        //Set Disabled
        self.img_naadi_by_doctor.isHidden = true
        self.is_selelction = ScreenType.naadi_by_sanaay
        self.lbl_naadi_by_doctor.textColor = UIColor.lightGray.withAlphaComponent(0.4)
        self.btn_naadi_by_doctor.layer.borderColor = UIColor.lightGray.withAlphaComponent(0.4).cgColor
        self.img_naadi_by_sanaay.image = UIImage.init(named: "icon_selected")
        self.btn_naadi_by_sanaay.layer.borderColor = AppColor.app_GreenColor.cgColor
        appDelegate.dic_patient_response?.assessment_type_done = "naadi_by_doctor_done"
    }
        
    
    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */
    
    func AlertClose() {
        let alert = UIAlertController.init(title: nil, message: "", preferredStyle: UIAlertController.Style.alert)
        
        let attributedMessage = NSMutableAttributedString(string: "Are you sure you want to close this test?", attributes: [NSAttributedString.Key.font: UIFont.AppFontMedium(16)])
        alert.setValue(attributedMessage, forKey: "attributedMessage")
        
        let actionCancel = UIAlertAction.init(title: "Cancel", style: UIAlertAction.Style.cancel, handler: { (action) in
            alert.dismiss(animated: true, completion: nil)
        })
        
        let actionOK = UIAlertAction.init(title: "Yes", style: UIAlertAction.Style.default, handler: { (action) in

            var is_back = false
            if self.is_new_Patient {
                is_back = self.back_to_home_vc()
            }
            else {
                is_back = self.back_to_patient_history_vc()
            }
            
            if is_back == false {
                self.navigationController?.popViewController(animated: true)
            }
            
        })
        
        alert.addAction(actionOK)
        alert.addAction(actionCancel)
        self.present(alert, animated: true, completion: nil)
        for textfield: UIView in (alert.textFields ?? [])! {
            let container: UIView = textfield.superview!
            let effectView: UIView = container.superview!.subviews[0]
            container.backgroundColor = UIColor.clear
            effectView.removeFromSuperview()
        }
    }
    
    func back_to_patient_history_vc() -> Bool {
        var is_back = false
        
        if let stackVCs = self.navigationController?.viewControllers {
            if let activeSubVC = stackVCs.first(where: { type(of: $0) == PatientHistoryVC.self }) {
                is_back = true
                self.navigationController?.popToViewController(activeSubVC, animated: true)
            }
        }
        return is_back
    }
    
    func back_to_home_vc() -> Bool {
        var is_back = false
        
        if let stackVCs = self.navigationController?.viewControllers {
            if let activeSubVC = stackVCs.first(where: { type(of: $0) == HomeVC.self }) {
                is_back = true
                self.navigationController?.popToViewController(activeSubVC, animated: true)
            }
        }
        return is_back
    }
     
    
    //MARK: - UIButton Action
    @IBAction func btn_Back_Action(_ sender: UIButton) {
        self.AlertClose()
    }
    
    @IBAction func btn_Naadi_Doctor_mode_Action(_ sender: UIControl) {
        UIView.animate(withDuration: 0.3) {
            self.is_selelction = ScreenType.naadi_by_doctor
            self.img_naadi_by_doctor.image = UIImage.init(named: "icon_selected")
            self.img_naadi_by_sanaay.image = UIImage.init(named: "icon_unselected")
        }
    }
    
    @IBAction func btn_Naadi_SaNaaY_mode_Action(_ sender: UIControl) {
        UIView.animate(withDuration: 0.3) {
            self.is_selelction = ScreenType.naadi_by_sanaay
            self.img_naadi_by_sanaay.image = UIImage.init(named: "icon_selected")
            self.img_naadi_by_doctor.image = UIImage.init(named: "icon_unselected")
        }
    }
    
    @IBAction func btn_Continue_Action(_ sender: UIControl) {
        if self.is_showingSaNaaYOnly {
            if self.is_selelction == ScreenType.naadi_by_sanaay {
                self.gotoPulseAssessmentInstruction()
            }
        }
        else {
            if self.is_selelction == .naadi_by_doctor {
                appDelegate.dic_patient_response?.assessment_type = "naadi_by_doctor"
                let obj = Story_Assessment.instantiateViewController(withIdentifier: "NaadiQuestionaireVC") as! NaadiQuestionaireVC
                self.navigationController?.pushViewController(obj, animated: true)
            }
            else {
                appDelegate.dic_patient_response?.assessment_type = "naadi_by_sanaay"
                self.gotoPulseAssessmentInstruction()
            }
        }
    }
    
    @objc func gotoPulseAssessmentInstruction() {
        ARBleManager.shareInstance.isBluetoothPermissionGiven(fromVC: self)
        if ARBleManager.shareInstance.isBleEnable {
            let objDialouge = PulseInstructionVC(nibName:"PulseInstructionVC", bundle:nil)
            objDialouge.delegate = self
            self.addChild(objDialouge)
            objDialouge.view.frame = CGRect.init(x: 0, y: 0, width: screenWidth, height: screenHeight)
            self.view.addSubview((objDialouge.view)!)
            objDialouge.didMove(toParent: self)
        }
    }
    
    func doneClicked_Action(_ isClicked: Bool) {
        let vc = ARBPLOximeterReaderVC.instantiate(fromAppStoryboard: .BPLDevices)
        vc.dic_response = appDelegate.dic_patient_response
        vc.is_showingSaNaaYOnly = self.is_showingSaNaaYOnly
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
  
}


