//
//  navItem.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-29.
//

import UIKit

class navItem: UINavigationItem {
    override func awakeFromNib() {
            super.awakeFromNib()
            // This hides the back button for the current view controller
            self.hidesBackButton = true
        }


}
