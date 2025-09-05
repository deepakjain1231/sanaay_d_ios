//
//  ChooseLanguage.swift
//  SaNaay
//
//  Created by DEEPAK JAIN on 18/11/24.
//

import UIKit

class ChooseLanguage: UIViewController {
    
    var selectedLanguage = UserDefaults.language
    var currentLanguage = UserDefaults.language
    @IBOutlet weak var lbl_title: UILabel!
    @IBOutlet weak var btn_English: UIButton!
    @IBOutlet weak var btn_Hindi: UIButton!
    @IBOutlet weak var icon_English: UIImageView!
    @IBOutlet weak var icon_Hindi: UIImageView!
    @IBOutlet weak var btn_Continue: UIButton!
    @IBOutlet weak var view_English_BG: UIView!
    @IBOutlet weak var view_Hindi_BG: UIView!
    
    private var arrLanguages = [SelectLanguage]()
    
    // MARK: View Life Cycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.btn_Hindi.backgroundColor = .clear
        self.btn_English.backgroundColor = .clear
        self.btn_Hindi.titleLabel?.font = UIFont.AppFontMedium(16)
        self.btn_English.titleLabel?.font = UIFont.AppFontMedium(16)
        self.btn_Continue.titleLabel?.font = UIFont.AppFontMedium(18)
        self.view_Hindi_BG.layer.borderWidth = 1
        self.view_English_BG.layer.borderWidth = 1
        self.view_Hindi_BG.layer.cornerRadius = 12
        self.view_English_BG.layer.cornerRadius = 12
        
        if currentLanguage.lowercased() == "english" {
            self.english_selection()
        } else {
            self.hindi_selection()
        }
    }
    
    func english_selection() {
        self.icon_English.image = UIImage(named: "icon_selected")
        self.icon_Hindi.image = UIImage(named: "icon_unselected")
        
        self.view_Hindi_BG.backgroundColor = .white
        self.view_English_BG.backgroundColor = UIColor.init(hex: "ECFFF1")
        self.view_English_BG.layer.borderColor = AppColor.app_GreenColor.cgColor
        self.view_Hindi_BG.layer.borderColor = AppColor.app_TextGrayColor.cgColor
    }
    
    func hindi_selection() {
        self.icon_Hindi.image = UIImage(named: "icon_selected")
        self.icon_English.image = UIImage(named: "icon_unselected")
        
        self.view_English_BG.backgroundColor = .white
        self.view_Hindi_BG.backgroundColor = UIColor.init(hex: "ECFFF1")
        self.view_Hindi_BG.layer.borderColor = AppColor.app_GreenColor.cgColor
        self.view_English_BG.layer.borderColor = AppColor.app_TextGrayColor.cgColor
    }
    
    // MARK: - Button Action
    @IBAction func btn_Back_Action(_ sender: UIControl) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btn_English_Action(_ sender: UIButton) {
        self.currentLanguage = "English"
        self.selectedLanguage = "English"
        self.english_selection()
    }
    
    @IBAction func btn_Hindi_Action(_ sender: UIButton) {
        self.currentLanguage = "Hindi"
        self.selectedLanguage = "Hindi"
        self.hindi_selection()
    }
    
    @IBAction func btn_Continue_Action(_ sender: UIControl) {
        UserDefaults.setLanguage(language: self.selectedLanguage)
        self.navigationController?.popViewController(animated: true)
    }
    
    
    
    
    
    
    
    
    
//    // MARK: UITableView Delegate and DataSource Methods
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return arrLanguages.count
//    }
//    
//    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
//        cell.alpha = 0.5
//        UIView.animate(withDuration: 0.05, delay: 0.02 * Double(indexPath.row)) {
//            cell.alpha = 1
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        guard let cell = tableView.dequeueReusableCell(withIdentifier: "LanguageCell") else {
//            return UITableViewCell()
//        }
//        cell.selectionStyle = .none
//        cell.backgroundColor = .clear
//        cell.textLabel?.text = "\(arrLanguages[indexPath.item].language)"
//        
//        return cell
//    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        tableView.deselectRow(at: indexPath, animated: true)
//        
////        self.currentLanguage = lang
////        self.selectedLanguage = lang
////        self.tableView.reloadData()
//       
////            if indexPath.row == 0 {
////                if self.currentLanguage != "en" {
////                    Localize.setCurrentLanguage("en")
////                    kUserDefaults.set("en", forKey: kAppLanguage)
////                    self.clearDataAndExitApp()
////                }
////            } else {
////                if self.currentLanguage != "hi" {
////                    Localize.setCurrentLanguage("hi")
////                    kUserDefaults.set("hi", forKey: kAppLanguage)
////                    self.clearDataAndExitApp()
////                }
////            }
//        
//    }
//    
}

