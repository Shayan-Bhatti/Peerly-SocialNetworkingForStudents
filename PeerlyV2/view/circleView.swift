//
//  circleView.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-20.
//

import UIKit

class circleView: UIImageView {
    
    override func awakeFromNib() {
            super.awakeFromNib()
            
            self.clipsToBounds = true
            self.layer.cornerRadius = self.frame.width/2
        }
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */

}
